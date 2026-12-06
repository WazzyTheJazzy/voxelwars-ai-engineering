assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-97-undo-fairgoer4.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau): the undo of d4-96-fairgoer4.luau.
-- Puts Hub.People.Fairgoer4 back at his Drop 4 place (pivot (-14, 4.1924228668212891, -43), rotation as recorded below) and sets UpperTorso.CanCollide and LowerTorso.CanCollide back to true.
-- Asserts he is where d4-96 left him first (a rig somebody moved since is never overwritten) and reads every value back.
local OLD = CFrame.new(-14, 4.1924228668212891, -43, 0.35112342238426208, 0, 0.936329185962677, 0, 1, 0, -0.936329185962677, 0, 0.35112348198890686)
local NEW = CFrame.new(-12.5, 4.1924228668212891, -45.5) * OLD.Rotation
local f4 = workspace:WaitForChild("Map"):WaitForChild("Hub"):WaitForChild("People"):WaitForChild("Fairgoer4") :: Model
local upper = f4:WaitForChild("UpperTorso") :: BasePart
local lower = f4:WaitForChild("LowerTorso") :: BasePart
local function same(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude < 0.001 and a.LookVector:Dot(b.LookVector) > 0.99999 and a.UpVector:Dot(b.UpVector) > 0.99999
end
if same(f4:GetPivot(), OLD) and upper.CanCollide and lower.CanCollide then
	return "already undone: Fairgoer4 at his Drop 4 place, torsos collide"
end
assert(same(f4:GetPivot(), NEW), "Fairgoer4 is neither at his Drop 4 place nor where d4-96 put him: " .. tostring(f4:GetPivot().Position))
f4:PivotTo(OLD)
upper.CanCollide = true
lower.CanCollide = true
task.wait()
assert(same(f4:GetPivot(), OLD), "the pivot did not come back")
assert(upper.CanCollide and lower.CanCollide, "the torsos did not take CanCollide true")
local colliding = {}
for _, d in f4:GetDescendants() do
	if d:IsA("BasePart") and d.CanCollide then
		table.insert(colliding, d.Name)
	end
end
table.sort(colliding)
return `undone: Fairgoer4 pivot ({f4:GetPivot().X}, {f4:GetPivot().Y}, {f4:GetPivot().Z}) as in report 120; colliding parts: {table.concat(colliding, ", ")}`
