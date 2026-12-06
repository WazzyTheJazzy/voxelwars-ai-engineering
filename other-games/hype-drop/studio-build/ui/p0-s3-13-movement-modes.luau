assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter fix round 1 (review luau-reviewer-1-client-core #1), chunk 13:
-- the DJ never walks, so no movement controller is made on any device (no thumbstick, no jump
-- button, no WASD). DropClient also sets GuiService.TouchControlsEnabled = false and disables the
-- PlayerModule's controls whenever the module lands; this edit-time layer covers a session where
-- the module is late. Run after chunk 1; idempotent. Expected return:
-- "Enum.DevTouchMovementMode.Scriptable / Enum.DevComputerMovementMode.Scriptable".
local StarterPlayer = game:GetService("StarterPlayer")
StarterPlayer.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
StarterPlayer.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
return tostring(StarterPlayer.DevTouchMovementMode)
	.. " / "
	.. tostring(StarterPlayer.DevComputerMovementMode)
