--[[
	Live tests: the real game code in the viewer's stand-in for Roblox. Slower than tests/run, so not part of check.sh.
	From the repo root:  lune run tests/live/run [part of a spec's name] [parts of the names of its tests ...]
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local T = require("../T")

local names = {}
for _, file in fs.readDir("tests/live") do
	local name = string.match(file, "^(.+%.live)%.luau$")
	if name and (not process.args[1] or string.find(name, process.args[1], 1, true)) then
		table.insert(names, name)
	end
end
table.sort(names)

-- These take minutes: say how each one went as soon as it is known.
local it = T.it
local function wanted(name: string): boolean
	for i = 2, #process.args do
		if string.find(name, process.args[i], 1, true) then
			return true
		end
	end
	return #process.args < 2
end
function T.it(name: string, fn: () -> ())
	if not wanted(name) then
		return
	end
	local failed, started = T.failed, os.clock()
	it(name, fn)
	local seconds = math.round(os.clock() - started)
	print(`  {if T.failed == failed then "ok  " else "FAIL"} {name} ({seconds} s)`)
	if T.failed > failed then
		print(`       {T.failures[#T.failures]}`)
	end
end

for _, name in names do
	local before = #T.failures
	local spec = require("./" .. name) :: any
	spec(T)
	print(`{name}: {if #T.failures == before then "ok" else "FAILED"}`)
end

print(`\n{T.passed} passed, {T.failed} failed`)
if T.failed > 0 then
	for _, failure in T.failures do
		print("  FAIL " .. failure)
	end
	process.exit(1)
end
