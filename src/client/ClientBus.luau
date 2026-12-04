--[[
	ClientBus: routes server combat events (tables with a Type field) to the client modules that care.
	ClientBus.on("Hit", fn) subscribes; handlers get the event table.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("Shared").Net)

local ClientBus = {}

local handlers: { [string]: { (any) -> () } } = {}

function ClientBus.on(eventType: string, fn: (any) -> ())
	handlers[eventType] = handlers[eventType] or {}
	table.insert(handlers[eventType], fn)
end

-- Fire locally (used for client-side predicted events).
function ClientBus.emit(event: any)
	local list = handlers[event.Type]
	if list then
		for _, fn in list do
			task.spawn(fn, event)
		end
	end
end

function ClientBus.init()
	Net.get("Combat").OnClientEvent:Connect(function(event)
		if type(event) == "table" and type(event.Type) == "string" then
			ClientBus.emit(event)
		end
	end)
end

return ClientBus
