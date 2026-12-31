-- The viewer's front door: picks the command. See README.md.
local process = require("@lune/process")
local stdio = require("@lune/stdio")

local Args = require("./lib/Args")

local COMMANDS =
	{ "model", "pose", "lineup", "contrast", "move", "map", "plan", "screen", "fight", "scene", "run", "list", "smoke" }

local list = table.clone(process.args)
local name = table.remove(list, 1)
if not name or not table.find(COMMANDS, name) then
	print(
		"usage: tools/viewer/viewer <command> ...\ncommands: "
			.. table.concat(COMMANDS, ", ")
			.. "\nEvery command is explained, with examples, in tools/viewer/README.md"
	)
	process.exit(if name and name ~= "help" and name ~= "--help" then 1 else 0)
end
local commands = {
	model = require("./commands/model"),
	pose = require("./commands/pose"),
	lineup = require("./commands/lineup"),
	contrast = require("./commands/contrast"),
	move = require("./commands/move"),
	map = require("./commands/map"),
	plan = require("./commands/plan"),
	scene = require("./commands/scene"),
	screen = require("./commands/screen"),
	fight = require("./commands/fight"),
	run = require("./commands/run"),
	list = require("./commands/list"),
	smoke = require("./commands/smoke"),
}
local ok, message = xpcall(function()
	commands[name](Args.parse(list))
end, function(problem)
	-- Mistakes in the command line are plain text; anything else keeps its trace.
	return if string.find(tostring(problem), ":%d+:") then `{problem}\n{debug.traceback()}` else tostring(problem)
end)
if not ok then
	stdio.ewrite("viewer: " .. tostring(message) .. "\n")
	process.exit(1)
end
