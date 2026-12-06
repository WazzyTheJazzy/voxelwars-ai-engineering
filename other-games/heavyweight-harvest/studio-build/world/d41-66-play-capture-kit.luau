assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-66-play-capture-kit.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; CLIENT datamodel of a play session started under ServerStorage.DevPlayLock)
-- The client side of a capture session; everything it makes is client-local and goes when play stops. After it, _G.WB141 holds:
--   WB.hide()                 every PlayerGui ScreenGui disabled (new ones too), the core GUI off and the two ScreenGuis inside the CoreGui.TopBarApp FOLDER (TopBarApp and TopBarScrim) disabled,
--                             ClientFx.Trail and ClientFx.Proxies emptied. Called by look() as well. (The first version of this kit looked for a ScreenGui named TopBarApp; in today's Studio it is a Folder, and the
--                             Roblox menu button and pill stayed in the first six frames. Those six were taken again with this version.)
--   WB.look(eye, at, fov)     hold the camera at CFrame.lookAt(eye, at), FieldOfView fov (default 70), Scriptable, by a render step at Last priority (the game's arrival moment sets the camera back to Custom
--                             a few seconds after joining; the binding wins every frame)
--   WB.weigh(D)               the game's own weigh-in camera for a pumpkin of diameter D (WeighIn.beginFull: the WeighCameraMark pulled back CameraPerDiameterStuds 0.5 x D along its look vector, aimed at
--                             the midpoint of the pumpkin's centre (the landing + BodyHeightStuds 5 / 2 x D / 7 up) and the ScaleDisplay), vertical FieldOfView 70
--   WB.stand(spec)            replaces the stand-ins: spec = { C5 = "FolkParent", ... } (MarkId -> template name in ReplicatedStorage.Assets.People): a client-local clone of the template, its PivotAboveFeet above
--                             the FolkMark's feet, turned as the mark's yaw says, Idle (507766388) playing looped
--   WB.info()                 what the client has: ScreenGuis enabled, ClientFx children, the stand-ins, the camera
--   WB.stop()                 give everything back (render step unbound, stand-ins destroyed, GUIs restored)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local STEP = "WB141Cam"
local IDLE = "rbxassetid://507766388"
local prev = (_G :: any).WB141
if prev then
	prev.stop()
end
local WB: any = { guis = {}, topbar = {}, target = nil, fov = 70 }
;(_G :: any).WB141 = WB
local standFolder = Instance.new("Folder")
standFolder.Name = "WB141Stand"
standFolder.Parent = workspace

function WB.hide()
	for _, g in lp:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") then
			if WB.guis[g] == nil then
				WB.guis[g] = g.Enabled
			end
			g.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	local topbar = game:GetService("CoreGui"):FindFirstChild("TopBarApp")
	if topbar then
		for _, g in topbar:GetChildren() do
			if g:IsA("ScreenGui") then
				if WB.topbar[g] == nil then
					WB.topbar[g] = g.Enabled
				end
				g.Enabled = false
			end
		end
	end
	local fx = workspace:FindFirstChild("ClientFx")
	if fx then
		for _, n in { "Trail", "Proxies" } do
			local f = fx:FindFirstChild(n)
			if f then
				f:ClearAllChildren()
			end
		end
	end
end

RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value, function()
	local cam = workspace.CurrentCamera
	if WB.target and cam then
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = WB.target
		cam.FieldOfView = WB.fov
	end
end)

function WB.look(eye: Vector3, at: Vector3, fov: number?): string
	WB.hide()
	WB.target, WB.fov = CFrame.lookAt(eye, at), fov or 70
	return string.format("camera (%.1f, %.1f, %.1f) -> (%.1f, %.1f, %.1f), FOV %d", eye.X, eye.Y, eye.Z, at.X, at.Y, at.Z, fov or 70)
end

function WB.weigh(D: number): string
	local stage = workspace.Map.Hub.WeighStage
	local mark, platform, display = stage.WeighCameraMark :: BasePart, stage.ScalePlatform :: BasePart, stage.ScaleDisplay :: BasePart
	local landing = platform.Position + Vector3.new(0, platform.Size.Y / 2, 0)
	local centre = landing + Vector3.new(0, 5 / 2 * (D / 7), 0)
	local focus = (centre + display.Position) / 2
	local eye = mark.Position - mark.CFrame.LookVector * (0 + D * 0.5)
	return string.format("weigh-in shot D %.1f: ", D) .. WB.look(eye, focus, 70)
end

function WB.stand(spec: { [string]: string }): string
	standFolder:ClearAllChildren()
	local marks: { [string]: Attachment } = {}
	for _, a in CS:GetTagged("FolkMark") do
		if a:IsA("Attachment") then
			marks[tostring(a:GetAttribute("MarkId"))] = a
		end
	end
	local people = RS:WaitForChild("Assets"):WaitForChild("People")
	local placed = {}
	for markId, tplName in spec do
		local a = assert(marks[markId], "no FolkMark " .. markId)
		local tpl = assert(people:FindFirstChild(tplName), "no template " .. tplName) :: Model
		local c = tpl:Clone()
		c.Name = tplName .. "_" .. markId
		c:PivotTo(a.WorldCFrame * CFrame.new(0, tpl:GetAttribute("PivotAboveFeet") :: number, 0))
		c.Parent = standFolder
		local animator = c:FindFirstChildWhichIsA("Animator", true) :: Animator
		local anim = Instance.new("Animation")
		anim.AnimationId = IDLE
		local track = animator:LoadAnimation(anim)
		track.Looped = true
		track:Play(0)
		table.insert(placed, markId .. "=" .. tplName)
	end
	table.sort(placed)
	return #placed .. " stand-in(s): " .. table.concat(placed, " ")
end

function WB.info(): string
	local on = {}
	for _, g in lp.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then
			table.insert(on, g.Name)
		end
	end
	local fx = {}
	local fxf = workspace:FindFirstChild("ClientFx")
	if fxf then
		for _, c in fxf:GetChildren() do
			table.insert(fx, c.Name .. "(" .. #c:GetChildren() .. ")")
		end
	end
	local cam = workspace.CurrentCamera
	return string.format("ScreenGuis enabled: [%s]; ClientFx: %s; stand-ins %d; camera %s at (%.1f, %.1f, %.1f) FOV %.0f; RenderStepped alive", table.concat(on, ","), table.concat(fx, " "), #standFolder:GetChildren(), tostring(cam.CameraType), cam.CFrame.X, cam.CFrame.Y, cam.CFrame.Z, cam.FieldOfView)
end

function WB.stop()
	pcall(function()
		RunService:UnbindFromRenderStep(STEP)
	end)
	standFolder:Destroy()
	for g, was in WB.guis do
		if g.Parent then
			g.Enabled = was
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
	for g, was in WB.topbar do
		if g.Parent then
			g.Enabled = was
		end
	end
	WB.target = nil
end

WB.hide()
return "_G.WB141 ready: hide, look, weigh, stand, info, stop. " .. WB.info()
