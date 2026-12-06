assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-34-parked-colliders-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- (Run twice: in report 141 it showed the six CostumeHat Handles cc=true; in the follow-up run of report 145, after d41-90 set them false, they are gone from the list and everything else is unchanged. They come back
-- to cc=true after any dressing pass that takes the hats off the rigs: the engine sets a Handle's CanCollide true about a second after its hat leaves a Humanoid rig, d41-101 and d41-102.)
-- Which parked pieces would COLLIDE once a dressing unparks them, and where: ServerStorage.SeasonParked holds the pieces that the dressing in force leaves out (report 141 section 2: the Halloween
-- Jack piles close the walk-side mouths of the Bed4/Bed5 gap and the open gate's frame is solid, which is why Bert and Mabel use the back lane in the Halloween dressing).
-- (The first run of this read, in the chunk numbered 34, was not saved when it ran; this file is the same read written out and run again.)
local SP = game:GetService("ServerStorage"):WaitForChild("SeasonParked")
local out = {}
local function fmt(v: Vector3): string
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
for _, item in SP:GetChildren() do
	local lines = {}
	local list = item:GetDescendants()
	table.insert(list, 1, item)
	for _, d in list do
		if d:IsA("BasePart") and d.CanCollide then
			table.insert(lines, string.format("    %s %s cc=true size %s at %s", d:GetFullName():sub(#SP:GetFullName() + 2), d.ClassName, fmt(d.Size), fmt(d.Position)))
		end
	end
	table.insert(out, string.format("%s (%s) ParkedFrom=%s ShowWhen=%s: %d colliding part(s)", item.Name, item.ClassName, tostring(item:GetAttribute("ParkedFrom")), tostring(item:GetAttribute("ShowWhen")), #lines))
	for _, l in lines do
		table.insert(out, l)
	end
end
return table.concat(out, "\n")
