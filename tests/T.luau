--[[
	Tiny test framework for Lune. Usage in a spec:
		return function(T)
			T.describe("thing", function()
				T.it("does x", function() T.eq(1 + 1, 2) end)
			end)
		end
]]

local T = {}
T.passed = 0
T.failed = 0
T.failures = {}

local prefix = {}

function T.describe(name: string, fn: () -> ())
	table.insert(prefix, name)
	fn()
	table.remove(prefix)
end

function T.it(name: string, fn: () -> ())
	local full = table.concat(prefix, " > ") .. " > " .. name
	local ok, err = pcall(fn)
	if ok then
		T.passed += 1
	else
		T.failed += 1
		table.insert(T.failures, full .. "\n      " .. tostring(err))
	end
end

local function fmt(v: any): string
	if type(v) == "number" then
		return string.format("%.6g", v)
	end
	return tostring(v)
end

function T.eq(actual: any, expected: any, msg: string?)
	if actual ~= expected then
		error(string.format("%sexpected %s, got %s", if msg then msg .. ": " else "", fmt(expected), fmt(actual)), 2)
	end
end

function T.near(actual: number, expected: number, tol: number?, msg: string?)
	if math.abs(actual - expected) > (tol or 1e-6) then
		error(string.format("%sexpected ~%s, got %s", if msg then msg .. ": " else "", fmt(expected), fmt(actual)), 2)
	end
end

function T.truthy(v: any, msg: string?)
	if not v then
		error((msg or "expected truthy") .. ", got " .. fmt(v), 2)
	end
end

function T.falsy(v: any, msg: string?)
	if v then
		error((msg or "expected falsy") .. ", got " .. fmt(v), 2)
	end
end

return T
