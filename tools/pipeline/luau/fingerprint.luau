-- Place fingerprint. Runs unchanged in Studio (execute_luau, datamodel_type "Edit") and in an
-- Open Cloud Luau execution session (`node T-Interactive/pipeline/foreman.mjs probe --universe U
-- --place P --fingerprint <out.json> [--version N]`), and returns ONE JSON string, so the two can
-- be diffed: `foreman.mjs stage-diff` compares it with the committed mirror manifest and,
-- optionally, with the Studio run (lib/stage-diff.mjs). Script Source is read under pcall: if a
-- context cannot read it, the script entry says sourceReadable=false and carries no hash (the
-- path and class still compare). djb2 over the raw Source bytes, the same hash as the mirror
-- manifest (tools/mirror/write-mirror.mjs). Each Script and LocalScript also carries
-- runContext (RunContext.Name) and enabled, read the way tools/mirror/dump-scripts.luau reads
-- them, except that a value it cannot read is left out (never guessed), so stage-diff sees
-- "not recorded" instead of a default. The services walked are the ones dump-scripts.luau
-- walks, so no mirrored script is out of view. A loaded place also holds engine-inserted
-- default scripts (PlayerModule tree, PlayerScriptsLoader, RbxCharacterSounds); this chunk
-- lists them, stage-diff classifies them against lib/engine-defaults.json. engineFlags holds
-- the settings that decide where the engine puts the player module (Workspace
-- PlayerScriptsUseInputActionSystem and AuthorityMode, StarterPlayer CreateDefaultPlayerModule),
-- each read under pcall; one that cannot be read is named in engineFlags.unreadable (Studio's
-- plugin security reads none of the three, 2026-09-26). The world, helmSeat,
-- collision and ui fields name Hold Fast's instances; for another game they read "missing" or
-- -1 on both sides and still compare.
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")

-- An EnumItem as its Name; a boolean, number or string as is; anything else is not recorded.
local function recordedValue(v: any): any
	if typeof(v) == "EnumItem" then return v.Name end
	local t = type(v)
	if t == "boolean" or t == "number" or t == "string" then return v end
	return nil
end

local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end

local out: { [string]: any } = {}
out.meta = { name = game.Name, placeId = game.PlaceId, gameId = game.GameId, placeVersion = game.PlaceVersion }

local scripts = {}
for _, svcName in { "Workspace", "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "SoundService", "Teams", "Chat", "TextChatService", "MaterialService" } do
	local okSvc, svc = pcall(function() return game:GetService(svcName) end)
	if okSvc and svc then
		local okDesc, descendants = pcall(function() return svc:GetDescendants() end)
		if okDesc then
			for _, inst in descendants do
				if inst:IsA("LuaSourceContainer") then
					local entry: { [string]: any } = { path = inst:GetFullName(), class = inst.ClassName }
					local okSrc, src = pcall(function() return (inst :: any).Source end)
					if okSrc and type(src) == "string" then
						entry.sourceReadable = true
						entry.bytes = #src
						entry.hash = djb2(src)
					else
						entry.sourceReadable = false
					end
					-- A LocalScript IsA Script too, as in dump-scripts.luau.
					if inst:IsA("Script") then
						local okRc, rc = pcall(function() return (inst :: any).RunContext.Name end)
						if okRc and type(rc) == "string" then entry.runContext = rc end
					end
					if inst:IsA("Script") or inst:IsA("LocalScript") then
						local okEn, en = pcall(function() return (inst :: any).Enabled end)
						if okEn and type(en) == "boolean" then entry.enabled = en end
					end
					table.insert(scripts, entry)
				end
			end
		end
	end
end
table.sort(scripts, function(a, b) return a.path < b.path end)
out.scripts = scripts

local engineFlags: { [string]: any } = {}
local unreadableFlags = {}
for _, spec in {
	{ "playerScriptsUseInputActionSystem", workspace, "PlayerScriptsUseInputActionSystem" },
	{ "authorityMode", workspace, "AuthorityMode" },
	{ "createDefaultPlayerModule", game:GetService("StarterPlayer"), "CreateDefaultPlayerModule" },
} do
	local okFlag, raw = pcall(function() return (spec[2] :: any)[spec[3]] end)
	local value = if okFlag then recordedValue(raw) else nil
	if value == nil then table.insert(unreadableFlags, spec[1]) else engineFlags[spec[1]] = value end
end
engineFlags.unreadable = unreadableFlags
out.engineFlags = engineFlags

local function countParts(root: Instance?): number
	if root == nil then return -1 end
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d:IsA("Terrain") then n += 1 end
	end
	return n
end

local map = workspace:FindFirstChild("Map")
local zones = {}
if map then
	for _, z in map:GetChildren() do zones[z.Name] = countParts(z) end
end
local spawns = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then table.insert(spawns, d:GetFullName()) end
end
table.sort(spawns)
local serverStorage = game:GetService("ServerStorage")
local templates = serverStorage:FindFirstChild("ShipTemplates")
local sloop = templates and templates:FindFirstChild("Sloop")
out.world = {
	workspaceParts = countParts(workspace),
	zones = zones,
	spawns = spawns,
	sloopParts = countParts(sloop),
	workspaceChildren = (function()
		local t = {}
		for _, c in workspace:GetChildren() do if not c:IsA("Camera") then table.insert(t, c.Name .. ":" .. c.ClassName) end end
		table.sort(t)
		return t
	end)(),
	serverStorageChildren = (function()
		local t = {}
		for _, c in serverStorage:GetChildren() do table.insert(t, c.Name) end
		table.sort(t)
		return t
	end)(),
	agentHelpers = serverStorage:FindFirstChild("AgentHelpers") ~= nil,
	voxelKit = serverStorage:FindFirstChild("VoxelKit") ~= nil,
}

local helmSeat = sloop and sloop:FindFirstChild("HelmSeat")
if helmSeat and helmSeat:IsA("BasePart") then
	out.helmSeat = { canCollide = helmSeat.CanCollide, canQuery = helmSeat.CanQuery, canTouch = helmSeat.CanTouch, massless = helmSeat.Massless, group = helmSeat.CollisionGroup }
else
	out.helmSeat = "missing"
end

local groups = {}
local okGroups, registered = pcall(function() return PhysicsService:GetRegisteredCollisionGroups() end)
if okGroups then
	for _, g in registered do table.insert(groups, g.name) end
	table.sort(groups)
end
local function collidable(a: string, b: string): any
	local ok, v = pcall(function() return PhysicsService:CollisionGroupsAreCollidable(a, b) end)
	return if ok then v else "error"
end
out.collision = {
	groups = groups,
	charactersShips = collidable("Characters", "Ships"),
	localCharacterShips = collidable("LocalCharacter", "Ships"),
	shipsShips = collidable("Ships", "Ships"),
	shipsGangplanks = collidable("Ships", "Gangplanks"),
}

local tags = {}
local okTags, allTags = pcall(function() return CollectionService:GetAllTags() end)
if okTags then
	for _, tag in allTags do tags[tag] = #CollectionService:GetTagged(tag) end
end
out.tags = tags

local remotes = {}
local remotesFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
if remotesFolder then
	for _, r in remotesFolder:GetChildren() do table.insert(remotes, r.Name .. ":" .. r.ClassName) end
	table.sort(remotes)
end
out.remotes = remotes

local hud = game:GetService("StarterGui"):FindFirstChild("ShipHud")
local function udim2(g: Instance?, prop: string): any
	if g == nil then return "missing" end
	local v = (g :: any)[prop]
	return string.format("{%.3f,%d},{%.3f,%d}", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
end
local sailColumn = hud and hud:FindFirstChild("HelmPanel") and hud.HelmPanel:FindFirstChild("SailColumn")
local returnButton = hud and hud:FindFirstChild("ReturnButton")
out.ui = {
	sailColumnPosition = udim2(sailColumn, "Position"),
	returnButtonPosition = udim2(returnButton, "Position"),
	returnButtonSize = udim2(returnButton, "Size"),
}

local lighting = game:GetService("Lighting")
local atmosphere = lighting:FindFirstChildOfClass("Atmosphere")
out.lighting = {
	brightness = math.floor(lighting.Brightness * 100 + 0.5) / 100,
	clockTime = math.floor(lighting.ClockTime * 10 + 0.5) / 10,
	atmosphereDensity = atmosphere and math.floor(atmosphere.Density * 100 + 0.5) / 100 or "none",
}

return HttpService:JSONEncode(out)
