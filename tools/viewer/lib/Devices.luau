-- Screens by name (scenes/devices.luau) or by size: "1024x768" has a mouse, "1024x768touch" is held in the hands.
local NAMED = require("../scenes/devices")

local TOP_BAR = 58

return function(name: string): any
	if NAMED[name] then
		return NAMED[name]
	end
	local w, h, kind = string.match(name, "^(%d+)x(%d+)(%a*)$")
	if not w or kind ~= "" and kind ~= "touch" then
		error(`unknown device "{name}"; see viewer list, or say 1024x768 or 1024x768touch`, 0)
	end
	local touch = kind == "touch"
	return {
		width = tonumber(w),
		height = tonumber(h),
		topInset = TOP_BAR,
		touch = touch,
		keyboard = not touch,
		mouse = not touch,
	}
end
