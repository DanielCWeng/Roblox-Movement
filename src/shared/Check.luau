--!strict
--[[
	Check: tests values that came from a client. A checker takes any value and returns true or false; it never errors.
		local isAim = Check.fields({ Direction = Check.direction, Target = Check.optional(Check.integer) })
]]

export type Checker = (value: any) -> boolean

local Check = {}

local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) < 1e7
end

function Check.number(low: number, high: number): Checker
	return function(value)
		return finite(value) and value >= low and value <= high
	end
end

function Check.integer(value: any): boolean
	return finite(value) and value % 1 == 0
end

-- User ids have long since passed ten billion, far more than any position or time in the game.
function Check.id(value: any): boolean
	return type(value) == "number" and value % 1 == 0 and math.abs(value) < 2 ^ 53
end

function Check.boolean(value: any): boolean
	return type(value) == "boolean"
end

function Check.text(maxLength: number): Checker
	return function(value)
		return type(value) == "string" and #value <= maxLength
	end
end

function Check.oneOf(allowed: { any }): Checker
	return function(value)
		return value ~= nil and table.find(allowed, value) ~= nil
	end
end

function Check.vector(value: any): boolean
	return typeof(value) == "Vector3" and finite(value.X) and finite(value.Y) and finite(value.Z)
end

function Check.direction(value: any): boolean
	return Check.vector(value) and math.abs(value.Magnitude - 1) < 0.05
end

function Check.optional(checker: Checker): Checker
	return function(value)
		return value == nil or checker(value)
	end
end

-- A table with exactly these fields. Unknown fields are refused.
function Check.fields(fields: { [string]: Checker }): Checker
	return function(value)
		if type(value) ~= "table" then
			return false
		end
		for key in value do
			if type(key) ~= "string" or not fields[key] then
				return false
			end
		end
		for key, checker in fields do
			if not checker(value[key]) then
				return false
			end
		end
		return true
	end
end

return Check
