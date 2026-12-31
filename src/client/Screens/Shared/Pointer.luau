--!strict
-- Pointer: a small card on the edge of the screen with the way and the studs to somebody who is out of sight.

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local EdgePlace = require("./EdgePlace")
local Look = require("../Kit/Look")
local Shape = require("../Kit/Shape")
local Sheet = require("../Kit/Sheet")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Write = require("../Kit/Write")

local Pointer = {}

-- Returns what to call every frame with whom it is about, or nil. Closer than nearStuds nobody has to be shown the way.
function Pointer.new(
	root: Frame,
	sign: string,
	paper: string,
	nearStuds: number
): (Shape.Shape, ClientTypes.Body?) -> ()
	local face, whole = Sheet({
		Name = "Way",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(76, 42),
		Visible = false,
		Parent = root,
	})
	Sign(Signs.button(sign), { Position = UDim2.fromOffset(6, 6), Size = 24, Parent = face }, { Paper = paper })
	local far = Write.line(face, "", {
		Font = "Clock",
		TextSize = Look.Small,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -34, 1, 0),
	})
	return function(shape, goal)
		local own = Bodies.mine()
		local studs = if goal and own then (goal.Root.Position - own.Root.Position).Magnitude else 0
		local place = if goal and studs > nearStuds then EdgePlace(shape, goal.Root.Position) else nil
		whole.Visible = place ~= nil
		if place then
			whole.Position = place
			far.Text = tostring(math.floor(studs))
		end
	end
end

return Pointer
