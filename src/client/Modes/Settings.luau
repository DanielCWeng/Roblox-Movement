--!strict
--[[
	Settings: what this player has chosen. Owner: MODES, which loads and saves it. Everybody reads it here.
		Settings.get("Shake")            Settings.watch("Shake", function(value) ... end)
]]

local List = require("@game/ReplicatedStorage/Shared/Config/Settings")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

local Settings = {
	Changed = Signal.new() :: Signal.Signal<string, any>,
}

local values: { [string]: any } = {}
for _, setting in List do
	values[setting.Id] = setting.Default
end

function Settings.get(id: string): any
	assert(values[id] ~= nil, `no setting called {id}`)
	return values[id]
end

function Settings.set(id: string, value: any)
	assert(values[id] ~= nil, `no setting called {id}`)
	if values[id] ~= value then
		values[id] = value
		Settings.Changed:Fire(id, value)
	end
end

-- Calls the handler now and on every change.
function Settings.watch(id: string, handler: (any) -> ()): () -> ()
	handler(Settings.get(id))
	local connection = Settings.Changed:Connect(function(changed, value)
		if changed == id then
			handler(value)
		end
	end)
	return function()
		connection:Disconnect()
	end
end

return Settings
