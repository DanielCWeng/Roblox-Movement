--[[
	Types: the Roblox data types handed to game code.

	Vector3, CFrame, Color3, UDim2, sequences and Enums come from Lune's own roblox library. This module adds the
	few it lacks (TweenInfo, Random, RaycastParams, ...) and the static helpers it is missing.

	Values built here are plain tables marked with TYPE, so the sandbox's `typeof` can name them.
]]

local roblox = require("@lune/roblox")

local Types = {}

Types.TYPE = "\1type"
local TYPE = Types.TYPE

local Vector3, CFrame, Enum = roblox.Vector3, roblox.CFrame, roblox.Enum

-- `typeof` and `type` as game code sees them.
function Types.typeof(value: any): string
	if type(value) == "table" then
		return rawget(value, TYPE) or "table"
	end
	return typeof(value)
end

function Types.type(value: any): string
	local raw = type(value)
	if raw == "table" then
		return if rawget(value, TYPE) then "userdata" else "table"
	elseif raw == "userdata" and typeof(value) == "Vector3" then
		return "vector"
	end
	return raw
end

-- Library tables extended with statics Lune does not have.
local function extend(library: any, extra: { [string]: any }): any
	return setmetatable(extra, { __index = library })
end

local NORMALS = {
	Right = Vector3.new(1, 0, 0),
	Left = Vector3.new(-1, 0, 0),
	Top = Vector3.new(0, 1, 0),
	Bottom = Vector3.new(0, -1, 0),
	Back = Vector3.new(0, 0, 1),
	Front = Vector3.new(0, 0, -1),
}

Types.Vector3 = extend(Vector3, {
	FromNormalId = function(id: any): any
		return NORMALS[id.Name]
	end,
	FromAxis = function(axis: any): any
		return Vector3.new(
			if axis.Name == "X" then 1 else 0,
			if axis.Name == "Y" then 1 else 0,
			if axis.Name == "Z" then 1 else 0
		)
	end,
})

-- An immutable value object with named fields.
local function record(typeName: string, fields: { [string]: any }): any
	fields[TYPE] = typeName
	return setmetatable({}, {
		__index = function(_, key)
			local v = fields[key]
			if v == nil and key ~= TYPE then
				error(`{tostring(key)} is not a valid member of {typeName}`, 2)
			end
			return v
		end,
		__newindex = function(_, key)
			error(`{typeName}.{tostring(key)} cannot be assigned to`, 2)
		end,
		__tostring = function()
			return typeName
		end,
	})
end

local function marked(typeName: string, fields: { [string]: any }): any
	local r = record(typeName, fields)
	rawset(r, TYPE, typeName)
	return r
end
Types.record = marked

local function enumItem(value: any, kind: any, default: any): any
	if value == nil then
		return default
	elseif type(value) == "string" then
		return kind[value]
	end
	return value
end

Types.TweenInfo = {
	new = function(
		time: number?,
		style: any,
		direction: any,
		repeatCount: number?,
		reverses: boolean?,
		delayTime: number?
	): any
		return marked("TweenInfo", {
			Time = time or 1,
			EasingStyle = enumItem(style, Enum.EasingStyle, Enum.EasingStyle.Quad),
			EasingDirection = enumItem(direction, Enum.EasingDirection, Enum.EasingDirection.Out),
			RepeatCount = repeatCount or 0,
			Reverses = reverses == true,
			DelayTime = delayTime or 0,
		})
	end,
}

-- Mutable parameter objects reject unknown fields, as the engine does.
local function params(typeName: string, defaults: { [string]: any }): any
	return {
		new = function(): any
			local values = {}
			for k, v in defaults do
				values[k] = if type(v) == "table" then table.clone(v) else v
			end
			local object = {
				[TYPE] = typeName,
				AddToFilter = function(_, item: any)
					local list = table.clone(values.FilterDescendantsInstances)
					if type(item) == "table" and rawget(item, TYPE) == nil then
						table.move(item, 1, #item, #list + 1, list)
					else
						table.insert(list, item)
					end
					values.FilterDescendantsInstances = list
				end,
			}
			return setmetatable(object, {
				__index = values,
				__newindex = function(_, key, value)
					if defaults[key] == nil then
						error(`{tostring(key)} is not a valid member of {typeName}`, 2)
					end
					values[key] = value
				end,
			})
		end,
	}
end

Types.RaycastParams = params("RaycastParams", {
	FilterDescendantsInstances = {},
	FilterType = Enum.RaycastFilterType.Exclude,
	IgnoreWater = false,
	CollisionGroup = "Default",
	RespectCanCollide = false,
	BruteForceAllSlow = false,
})
Types.OverlapParams = params("OverlapParams", {
	FilterDescendantsInstances = {},
	FilterType = Enum.RaycastFilterType.Exclude,
	MaxParts = 0,
	Tolerance = 0,
	CollisionGroup = "Default",
	RespectCanCollide = false,
	BruteForceAllSlow = false,
})

-- Random: deterministic from its seed (the sequence differs from the engine's).
local Random = {}
Random.__index = Random
Types.Random = {
	new = function(seed: number?): any
		local state = bit32.bxor(math.floor(math.abs(seed or 1337) * 1000003) % 4294967296, 0x9E3779B9)
		return setmetatable({ [TYPE] = "Random", state = if state == 0 then 1 else state }, Random)
	end,
}

local function nextUnit(self: any): number
	local x = self.state
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self.state = x
	return x / 4294967296
end

function Random:NextNumber(min: number?, max: number?): number
	local lo, hi = min or 0, max or 1
	return lo + (hi - lo) * nextUnit(self)
end
function Random:NextInteger(min: number, max: number): number
	return min + math.floor(nextUnit(self) * (max - min + 1))
end
function Random:NextUnitVector(): any
	local z = nextUnit(self) * 2 - 1
	local a = nextUnit(self) * math.pi * 2
	local r = math.sqrt(1 - z * z)
	return Vector3.new(r * math.cos(a), r * math.sin(a), z)
end
function Random:Shuffle(list: { any })
	for i = #list, 2, -1 do
		local j = self:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
end
function Random:Clone(): any
	return setmetatable({ [TYPE] = "Random", state = self.state }, Random)
end

Types.PathWaypoint = {
	new = function(position: any, action: any, label: string?): any
		return marked(
			"PathWaypoint",
			{ Position = position, Action = action or Enum.PathWaypointAction.Walk, Label = label or "" }
		)
	end,
}

function Types.dateTime(now: () -> number): any
	local function at(seconds: number): any
		return marked("DateTime", {
			UnixTimestamp = math.floor(seconds),
			UnixTimestampMillis = math.floor(seconds * 1000),
			ToIsoDate = function()
				return os.date("!%Y-%m-%dT%H:%M:%SZ", math.floor(seconds))
			end,
			ToUniversalTime = function()
				local d = os.date("!*t", math.floor(seconds)) :: any
				return {
					Year = d.year,
					Month = d.month,
					Day = d.day,
					Hour = d.hour,
					Minute = d.min,
					Second = d.sec,
					Millisecond = 0,
				}
			end,
			FormatUniversalTime = function(_, _format)
				return os.date("!%Y-%m-%d %H:%M", math.floor(seconds))
			end,
			FormatLocalTime = function(_, _format)
				return os.date("!%Y-%m-%d %H:%M", math.floor(seconds))
			end,
		})
	end
	return {
		now = function()
			return at(now())
		end,
		fromUnixTimestamp = at,
		fromUnixTimestampMillis = function(ms: number)
			return at(ms / 1000)
		end,
	}
end

-- The library names every script can see.
Types.globals = {
	Vector3 = Types.Vector3,
	CFrame = extend(CFrame, {}),
	TweenInfo = Types.TweenInfo,
	RaycastParams = Types.RaycastParams,
	OverlapParams = Types.OverlapParams,
	Random = Types.Random,
	PathWaypoint = Types.PathWaypoint,
}
for _, name in
	{
		"Vector2",
		"Color3",
		"UDim2",
		"UDim",
		"ColorSequence",
		"NumberSequence",
		"NumberSequenceKeypoint",
		"ColorSequenceKeypoint",
		"NumberRange",
		"Ray",
		"Region3",
		"Rect",
		"Font",
		"Axes",
		"Faces",
		"PhysicalProperties",
		"BrickColor",
		"Enum",
		"Content",
	}
do
	Types.globals[name] = roblox[name]
end

-- Lune's enum table has no KeyCode.Unknown, which mouse input carries.
Types.UnknownKey = Types.record("EnumItem", { Name = "Unknown", Value = 0, EnumType = roblox.Enum.KeyCode })
local keyCodes = setmetatable({ [Types.TYPE] = "Enum" }, {
	__index = function(_, key)
		if key == "Unknown" then
			return Types.UnknownKey
		elseif key == "GetEnumItems" then
			return function()
				local items = roblox.Enum.KeyCode:GetEnumItems()
				table.insert(items, 1, Types.UnknownKey)
				return items
			end
		end
		return (roblox.Enum.KeyCode :: any)[key]
	end,
	__tostring = function()
		return "Enum.KeyCode"
	end,
})
Types.globals.Enum = setmetatable({ [Types.TYPE] = "Enums" }, {
	__index = function(_, name)
		return if name == "KeyCode" then keyCodes else (roblox.Enum :: any)[name]
	end,
})

-- Piecewise-linear lookups shared by particles, beams, trails and gradients.
function Types.sampleNumber(sequence: any, t: number): number
	local keys = sequence.Keypoints
	local previous = keys[1]
	for i = 2, #keys do
		local key = keys[i]
		if t <= key.Time then
			local span = key.Time - previous.Time
			local a = if span > 0 then (t - previous.Time) / span else 1
			return previous.Value + (key.Value - previous.Value) * a
		end
		previous = key
	end
	return previous.Value
end

function Types.sampleColor(sequence: any, t: number): any
	local keys = sequence.Keypoints
	local previous = keys[1]
	for i = 2, #keys do
		local key = keys[i]
		if t <= key.Time then
			local span = key.Time - previous.Time
			return previous.Value:Lerp(key.Value, if span > 0 then math.max(0, (t - previous.Time) / span) else 1)
		end
		previous = key
	end
	return previous.Value
end

return Types
