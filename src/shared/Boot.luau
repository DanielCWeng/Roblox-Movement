--!strict
--[[
	Boot: starts the game's systems, so that no lane has to edit a main script.

	Every ModuleScript under the root whose name ends in "System" is a system:
		return {
			Needs = { "FightersSystem" },   -- optional: these start before me
			init = function() end,          -- optional: connect things, never yield, never use another system yet
			start = function() end,         -- optional: runs in its own thread, may yield
		}
	One system failing never stops the others: the error is reported and the game goes on without it.
]]

export type System = { Needs: { string }?, init: (() -> ())?, start: (() -> ())? }

local Boot = {}

-- Names in an order where everything a system needs comes first. Ties are alphabetical, so the order never varies.
function Boot.order(systems: { [string]: System }): { string }
	local names = {}
	for name in systems do
		table.insert(names, name)
	end
	table.sort(names)

	local order: { string } = {}
	local state: { [string]: string } = {}
	local function visit(name: string, from: string)
		assert(systems[name], `{from} needs {name}, which does not exist`)
		assert(state[name] ~= "Visiting", `{from} and {name} need each other`)
		if state[name] == "Done" then
			return
		end
		state[name] = "Visiting"
		for _, needed in systems[name].Needs or {} :: { string } do
			visit(needed, name)
		end
		state[name] = "Done"
		table.insert(order, name)
	end
	for _, name in names do
		visit(name, "Boot")
	end
	return order
end

function Boot.run(root: Instance)
	local systems: { [string]: System } = {}
	for _, module in root:GetDescendants() do
		if module:IsA("ModuleScript") and string.sub(module.Name, -6) == "System" then
			local ok, result: any = pcall(function()
				return (require :: any)(module)
			end)
			if ok then
				assert(not systems[module.Name], `two systems are called {module.Name}`)
				systems[module.Name] = result
			else
				warn(`[Boot] {module.Name} did not load: {result}`)
			end
		end
	end

	local order = Boot.order(systems)
	for _, name in order do
		local init = systems[name].init
		if init then
			local ok, message: any = pcall(init :: any)
			if not ok then
				warn(`[Boot] {name} failed to init: {message}`)
			end
		end
	end
	for _, name in order do
		local start = systems[name].start
		if start then
			task.spawn(start)
		end
	end
end

return Boot
