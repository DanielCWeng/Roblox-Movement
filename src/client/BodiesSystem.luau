--!strict
-- BodiesSystem: starts Bodies once the server's folder of fighters is there. Owner: CORE_KIT.

local Bodies = require("./Bodies")

return {
	start = function()
		Bodies.watch(workspace:WaitForChild("Fighters"))
	end,
}
