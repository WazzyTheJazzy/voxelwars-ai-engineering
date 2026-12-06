assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-95-templates-anatomy-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- What is inside the installed ReplicatedStorage.Assets.People: per template the descendant count, the class histogram, AnimSaves, scripts, Humanoids, tags, and the size and colours of the parts the experience
-- designer and the scripter will meet (the body colours as hex, the hat handle's size).
local CS = game:GetService("CollectionService")
local people = game:GetService("ReplicatedStorage").Assets.People
local function hex(c: Color3): string
	return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local out = {}
for _, c in people:GetChildren() do
	local hist: { [string]: number } = {}
	local scripts, humanoids, animSaves, tags = 0, 0, 0, 0
	local list = c:GetDescendants()
	for _, d in list do
		hist[d.ClassName] = (hist[d.ClassName] or 0) + 1
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Humanoid") then humanoids += 1 end
		if d.Name == "AnimSaves" then animSaves += 1 end
		tags += #CS:GetTags(d)
	end
	local h = {}
	for k, v in hist do table.insert(h, k .. "=" .. v) end
	table.sort(h)
	local colours = ""
	if c:IsA("Model") then
		local function col(p: string): string
			local part = c:FindFirstChild(p) :: BasePart?
			return if part then hex(part.Color) else "-"
		end
		colours = string.format(" | Head %s UpperTorso %s LeftUpperArm %s LeftUpperLeg %s", col("Head"), col("UpperTorso"), col("LeftUpperArm"), col("LeftUpperLeg"))
		local hat = c:FindFirstChildOfClass("Accessory")
		local handle = if hat then hat:FindFirstChild("Handle") :: BasePart? else nil
		if hat and handle then
			colours ..= string.format(" | hat %s handle %.2f x %.2f x %.2f %s", hat.Name, handle.Size.X, handle.Size.Y, handle.Size.Z, handle.ClassName)
		end
	else
		local handle = c:FindFirstChild("Handle") :: BasePart?
		if handle then
			colours = string.format(" | handle %.2f x %.2f x %.2f %s, HeadOffset %s", handle.Size.X, handle.Size.Y, handle.Size.Z, handle.ClassName, tostring(c:GetAttribute("HeadOffset")))
		end
	end
	table.insert(out, string.format("%s (%s): %d descendants, scripts %d, Humanoid %d, AnimSaves %d, tags %d; %s%s", c.Name, c.ClassName, #list, scripts, humanoids, animSaves, tags, table.concat(h, " "), colours))
end
return table.concat(out, "\n")
