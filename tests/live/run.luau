--[[
	Live tests: the real game code in the viewer's stand-in for Roblox. Slower than tests/run, so not part of check.sh.
	From the repo root:  lune run tests/live/run [part of a spec's name] [parts of the names of its tests ...]
	A name that matches nothing is a failure: a run of no tests would look like a good one.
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
local unmatched: { [string]: true } = {}
for i = 2, #process.args do
	unmatched[process.args[i]] = true
end
local function wanted(name: string): boolean
	local isWanted = #process.args < 2
	for i = 2, #process.args do
		if string.find(name, process.args[i], 1, true) then
			unmatched[process.args[i]] = nil
			isWanted = true
		end
	end
	return isWanted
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

for part in unmatched do
	T.failed += 1
	table.insert(T.failures, `no test has "{part}" in its name`)
end
if T.passed + T.failed == 0 then
	T.failed += 1
	table.insert(
		T.failures,
		`nothing was run: {if #names == 0 then `no spec has "{process.args[1]}" in its name` else "no test"}`
	)
end

print(`\n{T.passed} passed, {T.failed} failed`)
if T.failed > 0 then
	for _, failure in T.failures do
		print("  FAIL " .. failure)
	end
	process.exit(1)
end
