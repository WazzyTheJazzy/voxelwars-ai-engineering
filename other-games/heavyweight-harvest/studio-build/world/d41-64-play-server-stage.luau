assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-64-play-server-stage.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; SERVER datamodel of a play session started under ServerStorage.DevPlayLock)
-- Server side of a capture session: the player's character parked high and anchored (out of every frame, no proximity prompt in reach), and _G.WB141S:
--   S.pumpkin(D)            a demo pumpkin of diameter D (Templates.Pumpkin cloned, ScaleTo D / 7; the rosette hidden, the weight tag removed) on the ScalePlatform as StageService.landingCFrame poses it
--                           (the platform's top centre, facing away from the display); replaces the last one
--   S.grow(patch, slot, D)  a demo giant on Patches.<patch>.<slot>'s soil as PumpkinLook.slotPivot poses it (facing the slot's PromptAnchor), diameter D; replaces the last one
--   S.clear()               destroys every demo object
-- Everything lives under Workspace.WB141Demo of the SERVER datamodel and goes when play stops: Edit is never touched.
local Players = game:GetService("Players")
local SS = game:GetService("ServerStorage")
local prev = (_G :: any).WB141S
if prev then
	prev.clear()
end
local S: any = {}
;(_G :: any).WB141S = S
local demo = Instance.new("Folder")
demo.Name = "WB141Demo"
demo.Parent = workspace

function S.park(): string
	local n = 0
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if char and hrp then
			char:PivotTo(CFrame.new(0, 600, 0))
			hrp.Anchored = true
			n += 1
		end
	end
	return n .. " character(s) parked at y 600"
end

local function prepare(model: Model, name: string)
	model.Name = name
	for _, d in model:GetDescendants() do
		if d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			if d.Name == "Rosette" then
				d.Transparency = 1
			end
		end
	end
end

function S.pumpkin(D: number): string
	local old = demo:FindFirstChild("StagePumpkin")
	if old then
		old:Destroy()
	end
	local stage = workspace.Map.Hub.WeighStage
	local platform, display = stage.ScalePlatform :: BasePart, stage.ScaleDisplay :: BasePart
	local top = platform.Position + Vector3.new(0, platform.Size.Y / 2, 0)
	local away = Vector3.new(top.X - display.Position.X, 0, top.Z - display.Position.Z)
	local g = SS.Templates.Pumpkin:Clone()
	prepare(g, "StagePumpkin")
	g:ScaleTo(D / 7)
	g:PivotTo(CFrame.lookAt(top, top + away))
	g.Parent = demo
	local _, size = g:GetBoundingBox()
	return string.format("stage pumpkin D %.1f on the platform top (%.1f, %.1f, %.1f), bounding box %.1f x %.1f x %.1f", D, top.X, top.Y, top.Z, size.X, size.Y, size.Z)
end

function S.grow(patch: string, slot: string, D: number): string
	local old = demo:FindFirstChild("GrowGiant")
	if old then
		old:Destroy()
	end
	local s = workspace.Map.Patches[patch][slot]
	local soil, anchor = s.Soil :: BasePart, s.PromptAnchor :: BasePart
	local base = Vector3.new(soil.Position.X, soil.Position.Y + soil.Size.Y / 2, soil.Position.Z)
	local toward = Vector3.new(anchor.Position.X, base.Y, anchor.Position.Z)
	local g = SS.Templates.Pumpkin:Clone()
	prepare(g, "GrowGiant")
	g:ScaleTo(D / 7)
	g:PivotTo(CFrame.lookAt(base, toward))
	g.Parent = demo
	local _, size = g:GetBoundingBox()
	return string.format("%s.%s giant D %.1f on the soil top (%.1f, %.1f, %.1f), bounding box %.1f x %.1f x %.1f", patch, slot, D, base.X, base.Y, base.Z, size.X, size.Y, size.Z)
end

function S.clear()
	demo:ClearAllChildren()
end

return S.park() .. "; _G.WB141S ready: pumpkin(D), grow(patch, slot, D), park(), clear()"
