assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, view chunk (inspection only, nothing shipped): clones each existing Templates.Venues.<id> into the temporary
-- Workspace.P4_View, one every 40 studs along x from (400, 84, 300), each on a deck slab with the dark HeadlineScreen backdrop behind it, plus
-- the RB12 occluders cloned (read-only) from Templates.Gear: the fireworks rack from the Festival on, the jumbotron frames from the Stadium on.
-- Booth frame: venue pivot = (cx, 4, -42); anchors Anchor_fireworks (cx, 15.5, -38.2), Anchor_jumbotrons (cx, 12, -38.2) -> local z +3.8, y 11.5 / 8.
-- Run through execute_luau (Edit). Destroyed by the clean-up chunk.
local ServerStorage = game:GetService("ServerStorage")
local order = { "garage", "club", "festival", "stadium", "space" }
local view = workspace:FindFirstChild("P4_View")
if view then view:Destroy() end
view = Instance.new("Folder")
view.Name = "P4_View"
view.Parent = workspace

local function slab(name, size, cf, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = view
	return p
end

local out = {}
local venues = ServerStorage.Templates.Venues
for i, id in ipairs(order) do
	local tpl = venues:FindFirstChild(id)
	if tpl then
		local O = Vector3.new(400 + (i - 1) * 40, 84, 300)
		slab("Deck_" .. id, Vector3.new(36, 4, 40), CFrame.new(O + Vector3.new(0, -2, 14)), Color3.fromHex("2A1C4A"))
		slab("Backdrop_" .. id, Vector3.new(36, 24, 1), CFrame.new(O + Vector3.new(0, 18, -5.5)), Color3.fromHex("0B0716"))
		local c = tpl:Clone()
		c.Name = id
		c.Parent = view
		c:PivotTo(CFrame.new(O))
		local gear = ServerStorage.Templates.Gear
		if i >= 3 then
			local rack = gear.fireworks:Clone()
			rack.Name = "occluder_fireworks_" .. id
			rack.Parent = view
			rack:PivotTo(CFrame.new(O + Vector3.new(0, 11.5, 3.8)))
		end
		if i >= 4 then
			local jumbo = gear.jumbotrons:Clone()
			jumbo.Name = "occluder_jumbotrons_" .. id
			jumbo.Parent = view
			jumbo:PivotTo(CFrame.new(O + Vector3.new(0, 8, 3.8)))
		end
		out[#out + 1] = id .. " at " .. tostring(O)
	end
end
return table.concat(out, "\n")
