assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-07-reads.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Plain property reads for the bug re-check and the plan:
--   StarterPlayer's character settings (walk speed, jump) and the Humanoid defaults a player gets (jump height decides what can be climbed onto)
--   #27: the sample text that still sits in the saved place: every TextLabel Text under ScaleDisplay.DisplayGui, RecordsBoard.BoardFace.BoardGui and Assets.Ui.ScaleCount
--   the Signpost faces' words and the arch's title as saved (the server writes them at runtime)
--   workspace.Gravity and FallenPartsDestroyHeight (what happens to a player who falls off the world)
local HttpService = game:GetService("HttpService")
local out = {}
local sp = game:GetService("StarterPlayer")
table.insert(out, string.format("StarterPlayer: CharacterWalkSpeed %s, CharacterJumpPower %s, CharacterJumpHeight %s, AutoJumpEnabled %s, CharacterUseJumpPower %s, CharacterMaxSlopeAngle %s, LoadCharacterAppearance %s, CameraMode %s, DevCameraOcclusionMode %s",
	tostring(sp.CharacterWalkSpeed), tostring(sp.CharacterJumpPower), tostring(sp.CharacterJumpHeight), tostring(sp.AutoJumpEnabled), tostring(sp.CharacterUseJumpPower), tostring(sp.CharacterMaxSlopeAngle), tostring(sp.LoadCharacterAppearance), tostring(sp.CameraMode), tostring(sp.DevCameraOcclusionMode)))
table.insert(out, string.format("workspace: Gravity %s, FallenPartsDestroyHeight %s, StreamingEnabled %s, CurrentCamera FieldOfView %s", tostring(workspace.Gravity), tostring(workspace.FallenPartsDestroyHeight), tostring(workspace.StreamingEnabled), tostring(workspace.CurrentCamera.FieldOfView)))

local function texts(root: Instance?, label: string)
	if not root then table.insert(out, label .. ": MISSING") return end
	local t = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			local txt = (d :: any).Text
			table.insert(t, string.format("%s=%q(size %s)", d.Name, txt, tostring((d :: any).TextSize)))
		end
	end
	table.insert(out, label .. ": " .. (#t > 0 and table.concat(t, "; ") or "(no text labels)"))
end
local map = workspace.Map
texts(map.Hub.WeighStage.ScaleDisplay:FindFirstChild("DisplayGui"), "#27 ScaleDisplay.DisplayGui")
texts(map.Hub.RecordsBoard.BoardFace:FindFirstChild("BoardGui"), "#27 RecordsBoard.BoardFace.BoardGui")
texts(game:GetService("ReplicatedStorage"):FindFirstChild("Assets") and game:GetService("ReplicatedStorage").Assets.Ui:FindFirstChild("ScaleCount"), "#27 Assets.Ui.ScaleCount")
for _, n in ipairs({ "Board_Stall", "Board_Stage", "Board_Patches", "Board_Records" }) do
	local b = map.Hub.Signpost:FindFirstChild(n)
	if b then
		texts(b:FindFirstChild("FrontGui"), "Signpost " .. n .. " FrontGui")
	end
end
texts(map.FairPaths.FairArch.SignBoard:FindFirstChild("SignGui"), "FairArch SignGui")
texts(map.Hub.SeedStall:FindFirstChild("StallSign") and map.Hub.SeedStall.StallSign:FindFirstChild("SignGui"), "Stall sign")
texts(map.Hub.Podium.Plate1:FindFirstChild("PlateGui"), "Podium Plate1 PlateGui")
texts(map.Patches.Patch1.Gate.OwnerSign:FindFirstChild("SignGui"), "Patch1 OwnerSign")
texts(map.FestivalField.PrizeBeds.Bed1.BedSign:FindFirstChild("SignGui"), "Prize Bed1 BedSign")
-- the StarterGui HUD sample numbers (#27 also names HUD labels): list the ScreenGuis and the first text of each label that holds a digit
local sg = game:GetService("StarterGui")
local hudDigits = {}
for _, d in ipairs(sg:GetDescendants()) do
	if d:IsA("TextLabel") and string.find((d :: TextLabel).Text, "%d") then
		table.insert(hudDigits, d:GetFullName():gsub("^StarterGui%.", "") .. "=" .. (d :: TextLabel).Text)
	end
end
table.insert(out, "StarterGui text labels that hold a digit (" .. #hudDigits .. "): " .. table.concat(hudDigits, "; "))
return table.concat(out, "\n")
