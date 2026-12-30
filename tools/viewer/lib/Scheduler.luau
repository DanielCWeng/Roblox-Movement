--[[
	Scheduler: one machine's threads on the viewer's virtual clock, with the behaviour of Roblox's `task` library.
	Time only moves when the simulation steps, so a run is repeatable and can go faster than real time.
]]

local Scheduler = {}
Scheduler.__index = Scheduler

type Timer = { at: number, order: number, thread: thread, args: { any }?, since: number? }

-- `clock` returns the current virtual time; `onError(message)` receives uncaught script errors.
function Scheduler.new(clock: () -> number, onError: (string) -> ()): any
	local self = setmetatable({
		clock = clock,
		onError = onError,
		timers = {} :: { Timer },
		deferred = {} :: { any },
		cancelled = setmetatable({}, { __mode = "k" }) :: any,
		order = 0,
	}, Scheduler)
	self.library = self:buildLibrary()
	return self
end

function Scheduler:resume(thread: thread, ...: any)
	if self.cancelled[thread] or coroutine.status(thread) ~= "suspended" then
		return
	end
	local ok, message = coroutine.resume(thread, ...)
	if not ok then
		self.onError(tostring(message) .. "\n" .. debug.traceback(thread))
	end
end

-- Runs `fn` (or resumes a thread) now, up to its first yield.
function Scheduler:spawn(fn: any, ...: any): thread
	local thread = if type(fn) == "thread" then fn else coroutine.create(fn)
	self:resume(thread, ...)
	return thread
end

function Scheduler:defer(fn: any, ...: any): thread
	local thread = if type(fn) == "thread" then fn else coroutine.create(fn)
	table.insert(self.deferred, { thread, table.pack(...) })
	return thread
end

function Scheduler:schedule(thread: thread, seconds: number, args: any, since: number?)
	self.order += 1
	table.insert(
		self.timers,
		{ at = self.clock() + math.max(0, seconds), order = self.order, thread = thread, args = args, since = since }
	)
end

function Scheduler:delay(seconds: number, fn: any, ...: any): thread
	local thread = if type(fn) == "thread" then fn else coroutine.create(fn)
	self:schedule(thread, seconds, table.pack(...))
	return thread
end

-- Resumes everything that is due. Called once per frame, at Heartbeat.
function Scheduler:step()
	local now = self.clock() + 1e-7
	local due, rest = {}, {}
	for _, t in self.timers do
		table.insert(if t.at <= now then due else rest, t)
	end
	if #due == 0 then
		return
	end
	self.timers = rest
	table.sort(due, function(a, b)
		if a.at ~= b.at then
			return a.at < b.at
		end
		return a.order < b.order
	end)
	for _, t in due do
		if t.since then
			self:resume(t.thread, self.clock() - t.since)
		else
			self:resume(t.thread, table.unpack(t.args, 1, t.args.n))
		end
	end
end

-- Runs deferred threads until none are left (the engine's resumption points).
function Scheduler:flush()
	local rounds = 0
	while #self.deferred > 0 do
		rounds += 1
		if rounds > 80 then
			self.deferred = {}
			self.onError("Maximum event re-entrancy depth exceeded (deferred threads keep deferring)")
			return
		end
		local batch = self.deferred
		self.deferred = {}
		for _, d in batch do
			self:resume(d[1], table.unpack(d[2], 1, d[2].n))
		end
	end
end

function Scheduler:buildLibrary(): any
	local function wait(seconds: number?): number
		self:schedule(coroutine.running(), seconds or 0, nil, self.clock())
		return coroutine.yield()
	end
	return {
		wait = wait,
		spawn = function(fn, ...)
			return self:spawn(fn, ...)
		end,
		defer = function(fn, ...)
			return self:defer(fn, ...)
		end,
		delay = function(seconds, fn, ...)
			return self:delay(seconds or 0, fn, ...)
		end,
		cancel = function(thread)
			if type(thread) ~= "thread" then
				error("invalid argument #1 to 'cancel' (thread expected, got " .. type(thread) .. ")", 2)
			end
			self.cancelled[thread] = true
			if coroutine.status(thread) == "suspended" then
				coroutine.close(thread)
			end
		end,
		synchronize = function() end,
		desynchronize = function() end,
	}
end

return Scheduler
