-- Uninstall.luau — remove the Studio-only helpers before staging.
--
-- Run through execute_luau with datamodel_type = "Edit". Destroys
-- ServerStorage.AgentHelpers (GameStateBridge, AgentControl) and reports what it
-- removed. The publisher refuses to stage while the folder exists; a published
-- place must carry no test tooling, even Studio-guarded tooling.
local ServerStorage = game:GetService("ServerStorage")

local folder = ServerStorage:FindFirstChild("AgentHelpers")
if not folder then
	return "AgentHelpers: not present (nothing to remove)"
end
local names = {}
for _, child in folder:GetChildren() do
	table.insert(names, child.Name)
end
folder:Destroy()
return string.format("AgentHelpers removed (%d): %s", #names, table.concat(names, ", "))
