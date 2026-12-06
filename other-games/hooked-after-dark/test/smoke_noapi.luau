local World = require("./engine/World")
local Engine = World.Engine
local Bundle = require("./build/Bundle")

local co = Engine.newThread(Engine.harnessCtx, function()
	local w = World.new(Bundle, { verbose = true, apiAccess = false })
	w:bootServer()
	Engine.task.wait(1)
	local p = w:addPlayer("Tester")
	Engine.task.wait(5)
	print("screen:", table.concat(w:screenText(p), " | "))
end)
Engine.resume(co)
local guard = 0
while coroutine.status(co) ~= "dead" and guard < 30 * 120 do
	Engine.step(1 / 30)
	guard += 1
end
print("errors:", #Engine.errors)
for _, e in Engine.errors do
	print("ERR", e.ctx, e.err)
	print(e.trace)
end
for _, wn in Engine.warnings do
	print("WARN", wn.ctx, wn.msg)
end
