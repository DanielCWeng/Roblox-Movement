--[[ Tweens: TweenService and Tween, stepped on the machine's clock. ]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Types = require("./Types")

local Tweens = {}

local F = Instances.Fields
local DATA, MACHINE = F.data, F.machine
local State = roblox.Enum.PlaybackState

local function bounceOut(t: number): number
	if t < 1 / 2.75 then
		return 7.5625 * t * t
	elseif t < 2 / 2.75 then
		t -= 1.5 / 2.75
		return 7.5625 * t * t + 0.75
	elseif t < 2.5 / 2.75 then
		t -= 2.25 / 2.75
		return 7.5625 * t * t + 0.9375
	end
	t -= 2.625 / 2.75
	return 7.5625 * t * t + 0.984375
end

-- "In" versions; Out and InOut are derived.
local EASE_IN: { [string]: (number) -> number } = {
	Linear = function(t)
		return t
	end,
	Sine = function(t)
		return 1 - math.cos(t * math.pi / 2)
	end,
	Quad = function(t)
		return t * t
	end,
	Cubic = function(t)
		return t * t * t
	end,
	Quart = function(t)
		return t ^ 4
	end,
	Quint = function(t)
		return t ^ 5
	end,
	Exponential = function(t)
		return if t <= 0 then 0 else 2 ^ (10 * (t - 1))
	end,
	Circular = function(t)
		return 1 - math.sqrt(math.max(0, 1 - t * t))
	end,
	Back = function(t)
		return t * t * (2.70158 * t - 1.70158)
	end,
	Bounce = function(t)
		return 1 - bounceOut(1 - t)
	end,
	Elastic = function(t)
		if t <= 0 or t >= 1 then
			return math.clamp(t, 0, 1)
		end
		return -(2 ^ (10 * (t - 1))) * math.sin((t - 1 - 0.075) * 2 * math.pi / 0.3)
	end,
}

function Tweens.ease(alpha: number, style: any, direction: any): number
	local f = EASE_IN[style.Name]
	local d = direction.Name
	if d == "In" then
		return f(alpha)
	elseif d == "Out" then
		return 1 - f(1 - alpha)
	elseif alpha < 0.5 then
		return f(alpha * 2) / 2
	end
	return 1 - f((1 - alpha) * 2) / 2
end

local TWEENABLE = {
	number = true,
	boolean = true,
	CFrame = true,
	Rect = true,
	Color3 = true,
	UDim = true,
	UDim2 = true,
	Vector2 = true,
	Vector2int16 = true,
	Vector3 = true,
	EnumItem = true,
}

local function lerp(a: any, b: any, t: number): any
	local kind = typeof(a)
	if kind == "number" then
		return a + (b - a) * t
	elseif kind == "boolean" or kind == "EnumItem" then
		return if t >= 1 then b else a
	elseif kind == "UDim" then
		return (roblox :: any).UDim.new(a.Scale + (b.Scale - a.Scale) * t, a.Offset + (b.Offset - a.Offset) * t)
	elseif kind == "UDim2" then
		-- Written out so that fractional pixel offsets survive until layout, as they do in the engine.
		return (roblox :: any).UDim2.new(
			a.X.Scale + (b.X.Scale - a.X.Scale) * t,
			math.round(a.X.Offset + (b.X.Offset - a.X.Offset) * t),
			a.Y.Scale + (b.Y.Scale - a.Y.Scale) * t,
			math.round(a.Y.Offset + (b.Y.Offset - a.Y.Offset) * t)
		)
	elseif kind == "Rect" then
		return if t >= 1 then b else a
	end
	return a:Lerp(b, t)
end

local function finish(tween: any, state: any)
	local data = tween[DATA]
	local machine = tween[MACHINE]
	machine.tweens[tween] = nil
	data.state = state
	for key in data.goals do
		local owners = machine.tweenOwners[data.target]
		if owners and owners[key] == tween then
			owners[key] = nil
		end
	end
	Instances.fire(tween, "Completed", state)
end

local function apply(tween: any)
	local data = tween[DATA]
	local info = data.info
	local cycle = math.max(info.Time, 1e-6)
	local period = cycle * (if info.Reverses then 2 else 1)
	local t = data.elapsed - info.DelayTime
	if t < 0 then
		return
	end
	if not data.from then
		data.from = {}
		for key in data.goals do
			data.from[key] = data.target[key]
		end
	end
	local done = info.RepeatCount >= 0 and t >= period * (info.RepeatCount + 1)
	local alpha
	if done then
		alpha = if info.Reverses then 0 else 1
	else
		local into = t % period
		alpha = if into > cycle then 2 - into / cycle else into / cycle
	end
	local eased = Tweens.ease(alpha, info.EasingStyle, info.EasingDirection)
	for key, goal in data.goals do
		data.target[key] = if done and not info.Reverses then goal else lerp(data.from[key], goal, eased)
	end
	if done then
		finish(tween, State.Completed)
	end
end

function Tweens.step(machine: any, dt: number)
	if next(machine.tweens) == nil then
		return
	end
	local list = {}
	for tween in machine.tweens do
		table.insert(list, tween)
	end
	table.sort(list, function(a, b)
		return a[DATA].order < b[DATA].order
	end)
	for _, tween in list do
		if machine.tweens[tween] then
			tween[DATA].elapsed += dt
			apply(tween)
		end
	end
end

ClassDb.created("Tween", function(self)
	self[DATA] = { state = State.Begin, elapsed = 0, order = 0 }
end)
ClassDb.getter("Tween", "PlaybackState", function(self)
	return self[DATA].state
end)
ClassDb.getter("Tween", "Instance", function(self)
	return self[DATA].target
end)
ClassDb.getter("Tween", "TweenInfo", function(self)
	return self[DATA].info
end)
ClassDb.methods("TweenBase", {
	Play = function(self)
		local data, machine = self[DATA], self[MACHINE]
		if data.state == State.Playing then
			return
		end
		if data.state ~= State.Paused then
			data.elapsed, data.from = 0, nil
		end
		-- The newest tween of a property wins; an older one that loses every property is cancelled.
		local owners = machine.tweenOwners[data.target]
		if not owners then
			owners = {}
			machine.tweenOwners[data.target] = owners
		end
		for key in data.goals do
			local other = owners[key]
			if other and other ~= self and machine.tweens[other] then
				finish(other, State.Cancelled)
			end
			owners[key] = self
		end
		machine.tweenOrder += 1
		data.order = machine.tweenOrder
		data.state = State.Playing
		machine.tweens[self] = true
	end,
	Pause = function(self)
		if self[DATA].state == State.Playing then
			self[DATA].state = State.Paused
			self[MACHINE].tweens[self] = nil
		end
	end,
	Cancel = function(self)
		if self[MACHINE].tweens[self] or self[DATA].state == State.Paused then
			finish(self, State.Cancelled)
			self[DATA].from = nil
		end
	end,
})

ClassDb.methods("TweenService", {
	Create = function(self, target, info, goals)
		if not Instances.isInstance(target) then
			error("Unable to cast value to Object", 2)
		end
		for key, goal in goals do
			local current = target[key]
			local kind = Types.typeof(goal)
			if not TWEENABLE[kind] then
				error(
					`TweenService:Create property named '{key}' cannot be tweened due to type mismatch (property is a '{Types.typeof(
						current
					)}', but given type is '{kind}')`,
					2
				)
			end
			if Types.typeof(current) ~= kind then
				error(
					`TweenService:Create property named '{key}' cannot be tweened due to type mismatch (property is a '{Types.typeof(
						current
					)}', but given type is '{kind}')`,
					2
				)
			end
		end
		local tween = Instances.create(self[MACHINE], "Tween")
		local data = tween[DATA]
		data.target, data.info, data.goals = target, info, table.clone(goals)
		return tween
	end,
	GetValue = function(_, alpha, style, direction)
		return Tweens.ease(math.clamp(alpha, 0, 1), style, direction)
	end,
})

return Tweens
