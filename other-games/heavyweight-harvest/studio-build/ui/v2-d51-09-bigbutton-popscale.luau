assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 09: GameGui.BigButton's PopScale works again.
-- Drop 5's build (report 228, ui/v2-d5-02) gave the BigButton two UIScales: PressScale (from the kit's button holder) and then
-- PopScale. The engine applies only the FIRST UIScale child of a GuiObject (measured 2026-10-25: PressScale 1 + PopScale 0.5 drew
-- 100 x 100 px), so every BigButton motion FairPlay plays on PopScale (the press dip, the countdown's bump, the pop-in and the
-- leave) has been invisible live. The BigButton carries UiSkipAnim (ButtonFeel never wires it) and no script reads its
-- PressScale (grep of the 67 scripts, 2026-10-25: only ButtonFeel, LoadingScreen's Skip, Hud's chip and Season's face buttons
-- use a PressScale, each its own), so removing that unused UIScale makes PopScale the one that applies. The pull's Hold dips
-- the same button. Undo: ui/v2-d51-97-rollback.luau puts PressScale back first.
local big = game:GetService("StarterGui").GameGui.BigButton
assert(big:GetAttribute("UiSkipAnim") == true, "BigButton is not UiSkipAnim: ButtonFeel may use its PressScale")
assert(big:FindFirstChild("PopScale") and big.PopScale:IsA("UIScale"), "BigButton.PopScale is missing")
local press = big:FindFirstChild("PressScale")
if press == nil then
	return "BigButton has no PressScale: PopScale already applies"
end
assert(press:IsA("UIScale") and press.Scale == 1, "BigButton.PressScale is not the unused UIScale 1")
press:Destroy()
local scales = {}
for _, c in big:GetChildren() do
	if c:IsA("UIScale") then
		table.insert(scales, c.Name)
	end
end
return "BigButton UIScales now: " .. table.concat(scales, ", ")
