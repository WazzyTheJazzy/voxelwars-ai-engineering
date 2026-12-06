-- Edit baseline for WorldHarness (C115-C123) and C114's Edit reading, with a FRESH clone of Shared.Config/MetaConfig/Theme
-- (bug T68: the Edit VM caches an old Config). Run with execute_luau, datamodel_type "Edit", before a play session.
-- Leaves ServerStorage.VoxelTest attributes WorldBaseline and C114Edit; clear both when done.
-- Used by luau-scripter, vault-real-checks run, 2026-11-07.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local HttpService = game:GetService("HttpService")
local Shared = RS.Shared
local VT = SS.VoxelTest
local old = SS:FindFirstChild("_ScripterVerify")
if old then old:Destroy() end
local holder = Instance.new("Folder")
holder.Name = "_ScripterVerify"
for _, n in { "Config", "MetaConfig", "Theme" } do
	Shared[n]:Clone().Parent = holder
end
VT.MapPrint:Clone().Parent = holder
local REQ = 'ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")'
local NEW = 'game:GetService("ServerStorage"):WaitForChild("_ScripterVerify"):WaitForChild("Config")'
local function patched(src: Instance)
	local c = src:Clone()
	local s, e = c.Source:find(REQ, 1, true)
	assert(s, "no Config require in " .. src.Name)
	c.Source = c.Source:sub(1, s - 1) .. NEW .. c.Source:sub(e + 1)
	assert(not c.Source:find(REQ, 1, true), "second Config require in " .. src.Name)
	c.Parent = holder
end
patched(SSS.Server.Services.HubDress)
patched(VT.DressControls)
holder.Parent = SS
local ok, res = pcall(function()
	local Config = require(holder.Config)
	local MapPrint = require(holder.MapPrint)
	local HubDress = require(holder.HubDress)
	local DressControls = require(holder.DressControls)
	local WORLD = Config.Meta.Hub.World
	local layout = WORLD.Layout
	local map = workspace.Map
	local function find(m, path)
		local at = m
		for name in string.gmatch(path, "[^.]+") do
			at = if at then at:FindFirstChild(name) else nil
		end
		return at
	end
	local base = {}
	base.zones = MapPrint.Zones(map, MapPrint.RUNTIME)
	base.contract = (MapPrint.Contract(map, MapPrint.RUNTIME))
	base.expected = MapPrint.Expected(map, layout, MapPrint.RUNTIME)
	local town = SS:FindFirstChild(layout.Source)
	base.source = MapPrint.Source(town)
	local statues = {}
	for _, id in WORLD.Statues.ModeIds do
		local n = 0
		for _, d in town:GetDescendants() do
			if d:IsA("Model") and d.Name == WORLD.Statues.ModelPrefix .. id then n += 1 end
		end
		statues[id] = n
	end
	base.statues = statues
	local hidden = 0 -- BaseParts under Layout.Hides in the saved map (14)
	for _, path in layout.Hides do
		local t = find(map, path)
		if t then
			local reach = t:GetDescendants()
			table.insert(reach, t)
			for _, d in reach do
				if d:IsA("BasePart") then hidden += 1 end
			end
		end
	end
	base.hidden = hidden
	base.controls = DressControls.Run(map, HubDress, function() return true end) -- C119Edit
	VT:SetAttribute("WorldBaseline", HttpService:JSONEncode(base))
	local c114 = { zones = base.zones, sources = MapPrint.Sources(SS), looks = MapPrint.Looks(map, "CrateDisplay") }
	VT:SetAttribute("C114Edit", HttpService:JSONEncode(c114))
	local okL, problems, stats = HubDress.CheckLayout(map, town, layout)
	return { hidden = hidden, controlsFails = base.controls.fails, checkLayout = { ok = okL, problems = problems, stats = stats } }
end)
holder:Destroy()
if not ok then return "ERROR " .. tostring(res) end
return HttpService:JSONEncode(res)
