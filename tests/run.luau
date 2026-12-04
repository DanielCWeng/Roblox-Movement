--[[
	Runs every spec in tests/specs. From the repo root:  lune run tests/run
	Exits with code 1 if anything fails.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local T = require("./T")

local names = {}
for _, file in fs.readDir("tests/specs") do
	if string.match(file, "%.spec%.luau$") then
		table.insert(names, (string.gsub(file, "%.luau$", "")))
	end
end
table.sort(names)

for _, name in names do
	local spec = require("./specs/" .. name) :: any
	spec(T)
end

print(string.format("\n%d passed, %d failed", T.passed, T.failed))
if T.failed > 0 then
	for _, f in T.failures do
		print("  FAIL " .. f)
	end
	process.exit(1)
end
