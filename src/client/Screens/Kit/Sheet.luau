--!strict
--[[
	Sheet: a panel. Everything here is written on scoresheets: ivory paper, thin ruled lines, a dark edge, a hard shadow.
	Returns the face to write on and the whole thing to place and move.
]]

local Box = require("./Box")
local Look = require("./Look")
local Make = require("./Make")

export type Options = {
	Rules: number?, -- how many ruled lines; nil: none
	RulesFrom: number?, -- pixels from the top to the first
	Margin: boolean?, -- the red line down the left side, as on a real one
}

return function(props: { [string]: any }, options: Options?): (Frame, Frame)
	local face, whole = Box(props, { Face = "Ivory" })
	local o: Options = options or {}
	for i = 1, o.Rules or 0 do
		Make("Frame", {
			Name = "Rule",
			Position = UDim2.fromOffset(0, (o.RulesFrom or 0) + (i - 1) * Look.RuleGap),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = "Rule",
			BackgroundTransparency = 0.35,
			Parent = face,
		})
	end
	return face, whole
end
