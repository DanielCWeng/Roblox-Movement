--[[
	viewer run <file.luau>   a scene script of your own. The file returns function(Stage, args).
]]
local process = require("@lune/process")
return function(args: any)
	local path = args.words[1] or error("which file?", 0)
	local full = if string.sub(path, 1, 1) == "/" then path else process.cwd .. path
	-- Lune only takes relative paths: climb from this folder to the root of the disk and down again.
	local here = string.match(debug.info(1, "s"), '([^"%[%]]*)/[^/]*$') :: string
	if string.sub(here, 1, 1) ~= "/" then
		here = process.cwd .. here
	end
	local up = string.gsub(string.gsub(here, "/%./", "/"), "/+[^/]+", "../")
	local scene = (require)(up .. string.gsub(string.sub(full, 2), "%.luau$", ""))
	scene(require("../lib/Stage"), args)
end
