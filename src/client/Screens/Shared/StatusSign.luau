--!strict
-- StatusSign: something is wrong with a fighter: a small dark tile with its sign and what is left of its time below.

local Box = require("../Kit/Box")
local Make = require("../Kit/Make")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")

export type StatusSign = { Whole: Frame, show: (StatusSign, secondsLeft: number) -> () }

local TIME_HEIGHT = 5

local StatusSign = {}
StatusSign.__index = StatusSign

function StatusSign.new(props: { [string]: any }, id: string, size: number): StatusSign
	props.Name = id
	props.Size = UDim2.fromOffset(size, size)
	local face, whole = Box(props, { Face = "Ink", Line = 2, LineColor = "Flag", Shadow = 3 })
	Sign(Signs.status(id), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -TIME_HEIGHT / 2),
		Size = 24,
		Parent = face,
	}, { Paper = "Ivory", Main = "Flag" })
	local time = Make("Frame", {
		Name = "Time",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, TIME_HEIGHT),
		BackgroundColor3 = "Brass",
		Parent = face,
	})
	return setmetatable({ Whole = whole, Time = time, Longest = 0.1 }, StatusSign) :: any
end

function StatusSign.show(self: any, secondsLeft: number)
	self.Longest = math.max(self.Longest, secondsLeft)
	self.Time.Size = UDim2.new(secondsLeft / self.Longest, 0, 0, TIME_HEIGHT)
end

return StatusSign
