-- dump-scripts.luau — the Studio half of the script mirror.
--
-- Run this chunk through the built-in Studio MCP: `execute_luau` with
-- `datamodel_type: "Edit"` and the `studio_id` of the open place. It returns ONE
-- JSON string. Save the string verbatim to a file, then feed the file(s) to
-- `node T-Interactive/tools/mirror/write-mirror.mjs`, which writes one file per
-- script into `gamemaster/src-mirror/` with the DataModel path preserved.
--
-- Two modes, chosen by editing the constants below before each call:
--   MODE = "manifest"  every script's path, class, run context, line count and
--                      content hash — no Source. Small. Run this first.
--   MODE = "page"      Source for scripts (PAGE-1)*PAGE_SIZE+1 .. PAGE*PAGE_SIZE,
--                      in manifest order. Run once per page until every script
--                      in the manifest has a Source. If the MCP truncates the
--                      result, lower PAGE_SIZE; write-mirror.mjs detects a
--                      truncated Source because its hash will not match.
--
-- The hash is djb2 over the raw bytes of Source (see write-mirror.mjs for the
-- Node twin). It is a transfer check, not a security hash.
local MODE = "manifest" -- "manifest" | "page"
local PAGE = 1
local PAGE_SIZE = 20
local INCLUDE_AGENT_HELPERS = false -- ServerStorage.AgentHelpers is Studio-only tooling, not game code

local HttpService = game:GetService("HttpService")

-- Services that can hold scripts. Walking `game` itself hits services that throw
-- on GetDescendants at plugin security, so the list is explicit.
local SERVICE_NAMES = {
	"Workspace",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"ServerScriptService",
	"ServerStorage",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Lighting",
	"SoundService",
	"Teams",
	"TextChatService",
	"Chat",
	"MaterialService",
}

local function djb2(s)
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end

local function pathParts(inst)
	local parts = {}
	local cur = inst
	while cur and cur ~= game do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return parts
end

local function isAgentHelper(parts)
	return parts[1] == "ServerStorage" and parts[2] == "AgentHelpers"
end

local entries = {}
for _, serviceName in ipairs(SERVICE_NAMES) do
	local ok, service = pcall(game.GetService, game, serviceName)
	if ok and service then
		local okDesc, descendants = pcall(service.GetDescendants, service)
		if okDesc then
			for _, inst in ipairs(descendants) do
				if inst:IsA("LuaSourceContainer") then
					local parts = pathParts(inst)
					if INCLUDE_AGENT_HELPERS or not isAgentHelper(parts) then
						local okSrc, source = pcall(function()
							return inst.Source
						end)
						local runContext = nil
						if inst:IsA("Script") then
							local okRc, rc = pcall(function()
								return inst.RunContext.Name
							end)
							-- Unreadable stays nil (the manifest's null): never a guessed "Legacy".
							runContext = if okRc and type(rc) == "string" then rc else nil
						end
						local enabled = nil
						if inst:IsA("Script") or inst:IsA("LocalScript") then
							local okEn, en = pcall(function()
								return inst.Enabled
							end)
							-- not `okEn and en or nil`: that turns a disabled script's false into nil
							enabled = if okEn then en else nil
						end
						local lines = 0
						if okSrc and type(source) == "string" then
							lines = select(2, string.gsub(source, "\n", "\n")) + (#source > 0 and 1 or 0)
						end
						table.insert(entries, {
							pathParts = parts,
							path = table.concat(parts, "."),
							className = inst.ClassName,
							runContext = runContext,
							enabled = enabled,
							lines = lines,
							bytes = okSrc and #source or -1,
							hash = okSrc and djb2(source) or -1,
							sourceReadable = okSrc,
							_source = okSrc and source or nil,
						})
					end
				end
			end
		end
	end
end

table.sort(entries, function(a, b)
	return a.path < b.path
end)

local place = {
	name = game.Name,
	placeId = game.PlaceId,
	gameId = game.GameId,
	placeVersion = game.PlaceVersion,
}

local out = {
	format = "t-interactive-mirror/1",
	mode = MODE,
	place = place,
	total = #entries,
	pageSize = PAGE_SIZE,
	page = MODE == "page" and PAGE or nil,
	scripts = {},
}

if MODE == "manifest" then
	for _, e in ipairs(entries) do
		e._source = nil
		table.insert(out.scripts, e)
	end
else
	local first = (PAGE - 1) * PAGE_SIZE + 1
	local last = math.min(#entries, PAGE * PAGE_SIZE)
	for i = first, last do
		local e = entries[i]
		local copy = table.clone(e)
		copy.source = e._source
		copy._source = nil
		table.insert(out.scripts, copy)
	end
	out.range = { first = first, last = last }
	out.pages = math.ceil(#entries / PAGE_SIZE)
end

return HttpService:JSONEncode(out)
