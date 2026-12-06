assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 3 socketing, chunk 2b: FanPose_A.Body kept CollisionFidelity Default because chunk 2 set it before the
-- model was parented to Workspace (pilot finding 15: the property silently stays Default outside Workspace). FanPose_B..D
-- got it right (they were A2'd while in Workspace). Fix in place: park FanPose_A in Workspace, set Box, move it back.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local crowd = ReplicatedStorage.Assets.Crowd
local model = crowd.FanPose_A
model.Parent = workspace
model.Body.CollisionFidelity = Enum.CollisionFidelity.Box
model.Body.RenderFidelity = Enum.RenderFidelity.Automatic
model.Parent = crowd
return string.format("%s CollisionFidelity=%s RenderFidelity=%s parent=%s", model:GetFullName(), model.Body.CollisionFidelity.Name,
	model.Body.RenderFidelity.Name, model.Parent.Name)
