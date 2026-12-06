-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 7 of 7: the eight fix passes found by the
-- device-frame measurements and the preview captures, in the order they ran (one execute_luau call, Edit). Run after files
-- 1-6. The result is the build as handed off (reports/v2/49-experience-handoff-drop2.md).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local SG = game:GetService("StarterGui")
local function hex(h) return Color3.fromHex(h) end

do -- pass 1: a ScaleWithParentSize aspect clamps at the parent's height, so pieces that overhang their parent get explicit boxes
	local function fitBox(inst, size)
		inst.Size = size
		local a = inst:FindFirstChildOfClass("UIAspectRatioConstraint")
		if a then
			a.AspectType = Enum.AspectType.FitWithinMaxSize
			a.DominantAxis = Enum.DominantAxis.Width
			a.AspectRatio = 1
		end
	end
	local card = SG.MomentGui.ContestCard
	fitBox(card.Rosette, UDim2.new(1.36 / 6.9, 0, 1.36, 0))
	fitBox(SG.SatchelGui.Satchel.Pages.RibbonsPage.Heaviest.Portrait, UDim2.new(0.0678, 0, 1.25, 0))
	fitBox(game.ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal, UDim2.new(0.271, 0, 1.08, 0))
	local flag = SG.HudGui.GoalChip.Progress.Flag
	local fa = flag:FindFirstChildOfClass("UIAspectRatioConstraint")
	if fa then fa:Destroy() end
	flag.Size = UDim2.new(0.0509, 0, 2.3, 0) -- the bar keeps a 28:1 shape: 10 x 16 px at 844x390
end

do -- pass 2: the water gain tag a little wider, so a 4-digit gain fits at 14 px on 667x375
	local g = SG.ActionGui.Bubble.Buttons.WaterButton.GainLabel
	g.Size = UDim2.new(1.38, 0, 0.2317, 0)
	local pad = g:FindFirstChildOfClass("UIPadding")
	pad.PaddingLeft = UDim.new(0, 3)
	pad.PaddingRight = UDim.new(0, 3)
end

do -- pass 3: the stamp's weight reads left from the rosette, so a widened stamp never runs under the medal
	local wl = game.ReplicatedStorage.Assets.Ui.WeighStamp.WeightLabel
	wl.TextXAlignment = Enum.TextXAlignment.Left
	wl.AnchorPoint = Vector2.new(0, 0.5)
	wl.Position = UDim2.new(0, 52, 0.5, 1)
	wl.Size = UDim2.new(1, -58, 0.6, 0)
end

do -- pass 4: the card slimmer (aspect 6.9 -> 7.4) so it clears the thumbstick zone on big iPhones and iPads too
	local card = SG.MomentGui.ContestCard
	card.Size = UDim2.new(0.45, 0, 0.76923 / 7.4, 0)
	card:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = 7.4
	card:FindFirstChildOfClass("UISizeConstraint").MaxSize = Vector2.new(405, 405 / 7.4)
	card.Rosette.Size = UDim2.new(1.36 / 7.4, 0, 1.36, 0)
	card.TitleLabel.Position = UDim2.new(0.2, 0, 0.06, 0)
	card.TitleLabel.Size = UDim2.new(0.78, 0, 0.47, 0)
	card.DetailLabel.Position = UDim2.new(0.2, 0, 0.56, 0)
	card.DetailLabel.Size = UDim2.new(0.78, 0, 0.38, 0)
	card.MiniPodium.Size = UDim2.new(0.887, 0, 1.8, 0)
end

do -- pass 5 (preview capture): five distinct lanterns, a visible ghost, a bigger card rosette, the medal beside the portrait
	local lanterns = SG.HudGui.RoundMarker.Lanterns
	for n = 1, 5 do
		local l = lanterns["Lantern" .. n]
		l.BackgroundColor3 = hex("#5b4a3a") -- the world's unlit lantern colour
		l.CapTop.Size = UDim2.fromScale(1, 0.16)
		l.CapBottom.Size = UDim2.fromScale(1, 0.16)
	end
	SG.HudGui.GoalChip.Progress.Ghost.BackgroundTransparency = 0.45
	local card = SG.MomentGui.ContestCard
	card.Rosette.Size = UDim2.new(1.6 / 7.4, 0, 1.6, 0)
	card.Rosette.Position = UDim2.new(0, -12, 1, 0)
	for n = 1, 3 do
		local p = card.MiniPodium["Place" .. n]
		p.Portrait.Position = UDim2.new(0.6, 0, 0.05, 0)
		p.Medal.Position = UDim2.new(0.13, 0, 0.1, 0)
	end
end

do -- pass 6: the card title's outline is off on the paper forms (Thanks, First); the client turns it on for Placed
	SG.MomentGui.ContestCard.TitleLabel.Outline.Enabled = false
end

do -- pass 7: the ceremony pops each plate's medal: a PopScale on the Medal, centred so the pop grows in place
	local podium = workspace.Map.Hub.Podium
	for n = 1, 3 do
		local medal = podium["Plate" .. n].PlateGui.Medal
		medal.AnchorPoint = Vector2.new(0.5, 0.5)
		medal.Position = UDim2.new(0.035 + 0.74 * 120 / 2 / 400, 0, 0.5, 0)
		if not medal:FindFirstChild("PopScale") then
			local s = Instance.new("UIScale")
			s.Name = "PopScale"
			s.Scale = 1
			s.Parent = medal
		end
	end
end

do -- pass 8: the ripe tag's medal pops on its own when it appears or changes, not the whole Ripe row
	local medal = game.ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal
	if not medal:FindFirstChild("PopScale") then
		local s = Instance.new("UIScale")
		s.Name = "PopScale"
		s.Scale = 1
		s.Parent = medal
	end
end

return "v2-d2-07-fixes: 8 passes applied"
