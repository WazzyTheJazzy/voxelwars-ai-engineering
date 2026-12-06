assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-03-census.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- What is interactive or alive under Workspace.Map: every instance that is not a BasePart, Folder, Model or a plain modifier, by class
-- (prompts, click detectors, scripts, sounds, lights, emitters, GUIs, attachments, decals), the Models with their tags and attributes,
-- the CameraPoints, the districts' attributes, and ServerStorage / ReplicatedStorage.Assets / Workspace roots, for the dead-prop review.
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local map = workspace.Map

local function plain(v: any): any
	local t = typeof(v)
	if t == "string" or t == "number" or t == "boolean" then return v end
	if t == "Vector3" then return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z) end
	return tostring(v)
end
local function attrs(inst: Instance): { [string]: any }
	local o = {}
	for k, v in pairs(inst:GetAttributes()) do o[k] = plain(v) end
	return o
end
local function rel(inst: Instance): string
	return string.sub(inst:GetFullName(), 15) -- strip "Workspace.Map."
end

local out: { [string]: any } = {}

-- classes under Map
local classCount: { [string]: number } = {}
local interesting = {}
for _, d in ipairs(map:GetDescendants()) do
	classCount[d.ClassName] = (classCount[d.ClassName] or 0) + 1
	if d:IsA("ProximityPrompt") then
		table.insert(interesting, string.format("PROMPT %s | action=%s object=%s enabled=%s dist=%.1f hold=%.2f style=%s", rel(d), d.ActionText, d.ObjectText, tostring(d.Enabled), d.MaxActivationDistance, d.HoldDuration, tostring(d.Style)))
	elseif d:IsA("ClickDetector") then
		table.insert(interesting, "CLICK " .. rel(d) .. " dist=" .. d.MaxActivationDistance)
	elseif d:IsA("LuaSourceContainer") then
		table.insert(interesting, "SCRIPT " .. rel(d) .. " (" .. d.ClassName .. ")")
	elseif d:IsA("Sound") then
		table.insert(interesting, "SOUND " .. rel(d) .. " id=" .. d.SoundId .. " playing=" .. tostring(d.Playing))
	elseif d:IsA("Light") then
		table.insert(interesting, string.format("LIGHT %s (%s) brightness=%.1f range=%.1f enabled=%s", rel(d), d.ClassName, d.Brightness, (d :: any).Range or 0, tostring(d.Enabled)))
	elseif d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") or d:IsA("Beam") then
		table.insert(interesting, "FX " .. rel(d) .. " (" .. d.ClassName .. ") enabled=" .. tostring((d :: any).Enabled))
	elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
		table.insert(interesting, string.format("GUI %s (%s) enabled=%s adornee=%s", rel(d), d.ClassName, tostring(d.Enabled), d.Adornee and rel(d.Adornee) or "parent"))
	elseif d:IsA("Decal") or d:IsA("Texture") then
		table.insert(interesting, "DECAL " .. rel(d) .. " (" .. d.ClassName .. ")")
	elseif d:IsA("Humanoid") or d:IsA("Animator") or d:IsA("Seat") or d:IsA("VehicleSeat") or d:IsA("TrussPart") or d:IsA("Tool") or d:IsA("RemoteEvent") then
		table.insert(interesting, "OTHER " .. rel(d) .. " (" .. d.ClassName .. ")")
	end
end
out.classCount = classCount
out.interesting = interesting

-- Models (not the rig internals) with tags and attributes
local models = {}
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("Model") then
		local tags = CollectionService:GetTags(d)
		table.sort(tags)
		local pv = d:GetPivot().Position
		table.insert(models, string.format("%s | pivot (%.1f,%.1f,%.1f) | tags %s | attrs %s", rel(d), pv.X, pv.Y, pv.Z, table.concat(tags, ","), HttpService:JSONEncode(attrs(d))))
	end
end
out.models = models

-- CameraPoints
local cps = {}
for _, p in ipairs(CollectionService:GetTagged("CameraPoint")) do
	if p:IsDescendantOf(map) then
		table.insert(cps, string.format("%s | pos (%.0f,%.0f,%.0f) | %s", rel(p), (p :: BasePart).Position.X, (p :: BasePart).Position.Y, (p :: BasePart).Position.Z, HttpService:JSONEncode(attrs(p))))
	end
end
out.cameraPoints = cps

-- district folders and their attributes; Bounds / Connection flags
local districts = {}
for _, name in ipairs({ "MorePatches", "MarketLane", "GlasshouseGarden", "FestivalField" }) do
	local z = map:FindFirstChild(name)
	if z then
		local line = name .. " attrs " .. HttpService:JSONEncode(attrs(z))
		for _, d in ipairs(z:GetDescendants()) do
			if d:IsA("BasePart") and (d.Name == "Bounds" or d.Name == "Connection") then
				line ..= string.format(" | %s %s C=%s Q=%s T=%s tr=%.2f size (%.0f,%.0f,%.0f) pos (%.1f,%.1f,%.1f)", rel(d), d.ClassName, tostring(d.CanCollide), tostring(d.CanQuery), tostring(d.CanTouch), d.Transparency, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z)
			end
		end
		table.insert(districts, line)
	end
end
out.districts = districts

-- roots
local function names(inst: Instance?, depth: number): { string }
	local r = {}
	if not inst then return r end
	for _, c in ipairs(inst:GetChildren()) do
		local n = c.Name .. ":" .. c.ClassName
		if depth > 1 and #c:GetChildren() > 0 then
			n ..= " {" .. table.concat(names(c, depth - 1), ", ") .. "}"
		elseif #c:GetChildren() > 0 then
			n ..= " (" .. #c:GetChildren() .. ")"
		end
		table.insert(r, n)
	end
	return r
end
out.serverStorage = names(game:GetService("ServerStorage"), 2)
local rs = game:GetService("ReplicatedStorage")
out.replicatedStorage = names(rs, 1)
local assets = rs:FindFirstChild("Assets")
out.assets = names(assets, 2)
return HttpService:JSONEncode(out)
