-- HYPE DROP Phase 2 socketing, chunk 8: cleanup after verification. Destroys the temporary preview and inspection scenes and moves the 14 Meshy
-- imports out of Workspace (they were cloned into the templates; every mesh and texture id is recorded in art/meshy/meshes.json and in the
-- comments of chunks 1-5, so they can be re-imported). Refuses to run unless every template exists. Run through execute_luau (Edit).
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")

for _, id in ipairs({ "lightbars", "haze", "speakers", "confetti", "lasers", "ledpanels", "mirrorball", "sparks", "fireworks", "jumbotrons", "hologram" }) do
	assert(SS.Templates.Gear:FindFirstChild(id) and RS.Assets.GearPreview:FindFirstChild(id), "template missing: " .. id .. ", do not delete the imports")
end
assert(SS.Templates.Booth:FindFirstChild("DJDeck"), "DJDeck missing")
assert(RS.Assets.Accessories:FindFirstChild("DJHeadphones"), "DJHeadphones missing")

local removed = {}
for _, name in ipairs({ "P2_Preview", "P2_Inspect" }) do
	local f = workspace:FindFirstChild(name)
	if f then
		f:Destroy()
		removed[#removed + 1] = name
	end
end
for _, name in ipairs({
	"lightbars.Mount", "haze.HazeUnit", "confetti.Cannon", "lasers.Body", "ledpanels.LedFrame", "mirrorball.Ball", "sparks.SparkBase",
	"fireworks.Rack", "jumbotrons.JumboFrame", "hologram.Figure", "hologram.Projector", "deck.DeckBody", "deck.Jog", "accessories.DJHeadphones",
}) do
	local imp = workspace:FindFirstChild(name)
	if imp then
		imp:Destroy()
		removed[#removed + 1] = name
	end
end

workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 4, 0)) -- the preview captures left the editor camera far away

local kids, leftovers = {}, {}
for _, c in ipairs(workspace:GetChildren()) do kids[#kids + 1] = c.Name end
for _, d in ipairs(game:GetDescendants()) do
	if d.Name:sub(1, 3) == "P2_" then leftovers[#leftovers + 1] = d:GetFullName() end
end
return string.format("removed %d: %s\nWorkspace children: %s\nleftover P2_ instances: %s", #removed, table.concat(removed, ", "), table.concat(kids, ", "), #leftovers == 0 and "none" or table.concat(leftovers, ", "))
