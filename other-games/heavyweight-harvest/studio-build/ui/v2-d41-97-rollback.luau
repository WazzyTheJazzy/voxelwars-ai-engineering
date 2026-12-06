assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16): the rollback of this run
-- (NOT RUN by the experience-designer). It destroys exactly what chunks 01-15 created, and nothing else:
--   MODE "all":    ReplicatedFirst.LoadingBackdrop, ReplicatedFirst.LoadingGui, ReplicatedStorage.Assets.Ui.FolkBadge,
--                  FolkSay, GrowerSign, TrolleyCard, and StarterGui.ActionGui.Bubble.Buttons.TalkButton;
--   MODE "should": only the two hidden SHOULD pieces, Assets.Ui.TrolleyCard (S1) and ActionGui...TalkButton (S2), for
--                  the Mon 19 Oct cut (Game Master decision 6).
-- It also removes any capture or check rig left in CoreGui (ZZ_D41Capture, ZZ_D41MobileCheck, ZZ_D41Measure).
-- Chunk 06 renamed only pieces chunk 04 had created, and chunks 07, 08, 13, 14 and 15 changed only this run's pieces,
-- so destroying the trees undoes them too. No shipped instance was changed by this run except the new TalkButton
-- added beside the bubble's buttons. Roll back any LoadingScreen, FairFolk, FolkTalk, GrowerBeds or ActionBubble code
-- that finds these Names together with the UI. Nothing was saved or published.
local MODE = "all" -- "all" or "should"
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local SG = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local removed: { string } = {}
local function drop(inst: Instance?)
	if inst then
		table.insert(removed, inst:GetFullName())
		inst:Destroy()
	end
end
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
local buttons = SG:FindFirstChild("ActionGui")
buttons = buttons and buttons:FindFirstChild("Bubble")
buttons = buttons and buttons:FindFirstChild("Buttons")
drop(ui and ui:FindFirstChild("TrolleyCard"))
drop(buttons and buttons:FindFirstChild("TalkButton"))
if MODE == "all" then
	drop(RF:FindFirstChild("LoadingBackdrop"))
	drop(RF:FindFirstChild("LoadingGui"))
	drop(ui and ui:FindFirstChild("FolkBadge"))
	drop(ui and ui:FindFirstChild("FolkSay"))
	drop(ui and ui:FindFirstChild("GrowerSign"))
end
for _, name in { "ZZ_D41Capture", "ZZ_D41MobileCheck", "ZZ_D41Measure" } do
	drop(CoreGui:FindFirstChild(name))
end
if _G.D41CaptureView then
	workspace.CurrentCamera.CFrame = _G.D41CaptureView.cframe
	workspace.CurrentCamera.FieldOfView = _G.D41CaptureView.fov
	_G.D41CaptureView = nil
end
_G.D41Capture = nil
return string.format("rollback (%s): removed %d: %s", MODE, #removed, table.concat(removed, ", "))
