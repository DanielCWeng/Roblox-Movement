--[[
	Signal: RBXScriptSignal and RBXScriptConnection. Handlers run immediately, each in its own thread, like
	Workspace.SignalBehavior = Immediate; with `scheduler.deferSignals` they run at the next resumption point.
	The newest connection runs first, as in the engine (the documentation promises no order at all).
]]

local Types = require("./Types")

local TYPE = Types.TYPE

local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
	if not self.Connected then
		return
	end
	self.Connected = false
	local list = self.signal.list
	local i = table.find(list, self)
	if i then
		-- Copy on write: a firing signal keeps iterating over the list it started with.
		list = table.clone(list)
		table.remove(list, i)
		self.signal.list = list
	end
end
Connection.disconnect = Connection.Disconnect

local Signal = {}
Signal.__index = Signal

function Signal.new(scheduler: any): any
	return setmetatable({ [TYPE] = "RBXScriptSignal", scheduler = scheduler, list = {} }, Signal)
end

function Signal:Connect(fn: (...any) -> ()): any
	if type(fn) ~= "function" and not (type(fn) == "table" and getmetatable(fn :: any)) then
		error("Attempt to connect failed: Passed value is not a function", 2)
	end
	local c = setmetatable({ [TYPE] = "RBXScriptConnection", signal = self, fn = fn, Connected = true }, Connection)
	local list = table.clone(self.list)
	table.insert(list, c)
	self.list = list
	return c
end
Signal.connect = Signal.Connect
Signal.ConnectParallel = Signal.Connect

function Signal:Once(fn: (...any) -> ()): any
	local c
	c = self:Connect(function(...)
		c:Disconnect()
		fn(...)
	end)
	return c
end

function Signal:Wait(): ...any
	local thread = coroutine.running()
	self:Once(function(...)
		self.scheduler:resume(thread, ...)
	end)
	return coroutine.yield()
end
Signal.wait = Signal.Wait

function Signal:fire(...: any)
	local list = self.list
	if #list == 0 then
		return
	end
	local scheduler = self.scheduler
	for i = #list, 1, -1 do
		local c = list[i]
		if c.Connected then
			if scheduler.deferSignals then
				local packed = table.pack(...)
				scheduler:defer(function()
					if c.Connected then
						c.fn(table.unpack(packed, 1, packed.n))
					end
				end)
			else
				scheduler:spawn(c.fn, ...)
			end
		end
	end
end

function Signal:disconnectAll()
	for _, c in self.list do
		c.Connected = false
	end
	self.list = {}
end

return Signal
