--!strict
--[[
	HealthBar: a rank of ten squares, light and dark like a row of the board. What has just been lost stays pale for a moment
	and then runs out. Under 30 % it turns to the colour of a falling flag.
]]

local Box = require("./Box")
local Look = require("./Look")
local Make = require("./Make")
local Numbers = require("./Numbers")
local Theme = require("./Theme")

export type HealthBar = {
	Whole: Frame,
	show: (HealthBar, health: number, max: number, dt: number) -> (),
}

local SQUARES = 10
local LOW = 0.3
local HOLD_SECONDS = 0.5
local DRAIN_PER_SECOND = 0.6 -- of the whole bar

local HealthBar = {}
HealthBar.__index = HealthBar

-- options.Line, options.Shadow as in Kit/Box. options.Number: size of the figure on it, nil for none.
function HealthBar.new(
	props: { [string]: any },
	options: { Line: number?, Shadow: number?, Number: number?, Mirrored: boolean? }
): HealthBar
	local face, whole = Box(props, { Face = "Shade", Line = options.Line, Shadow = options.Shadow, Clip = true })
	local side = if options.Mirrored then 1 else 0
	local function part(name: string, color: string): Frame
		return Make("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(side, 0),
			Position = UDim2.fromScale(side, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color,
			Parent = face,
		})
	end
	local lost, full = part("Lost", "Lost"), part("Full", "Mint")
	for i = 2, SQUARES, 2 do
		Make("Frame", {
			Name = "Square",
			Position = UDim2.fromScale((i - 1) / SQUARES, 0),
			Size = UDim2.fromScale(1 / SQUARES, 1),
			BackgroundColor3 = "Ebony",
			BackgroundTransparency = 0.84,
			ZIndex = 2,
			Parent = face,
		})
	end
	local number = if options.Number
		then Make("TextLabel", {
			Name = "Number",
			Font = "Clock",
			TextSize = options.Number,
			TextColor3 = "Ivory",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Parent = whole,
		}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.TitleOutline }) })
		else nil
	return setmetatable({
		Whole = whole,
		Full = full,
		Lost = lost,
		Number = number,
		Share = -1,
		Pale = 1,
		Since = 0,
		Low = nil,
		Says = nil,
	}, HealthBar) :: any
end

function HealthBar.show(self: any, health: number, max: number, dt: number)
	local share = math.clamp(health / math.max(max, 1), 0, 1)
	if share ~= self.Share then
		if share < self.Share then
			self.Since = 0
		end
		self.Share = share
		self.Full.Size = UDim2.fromScale(share, 1)
		local low = share < LOW
		if low ~= self.Low then
			self.Low = low
			self.Full.BackgroundColor3 = Theme.color(if low then "Flag" else "Mint")
		end
	end
	if self.Number then
		local says = Numbers.write(math.ceil(health))
		if says ~= self.Says then
			self.Says = says
			self.Number.Text = says
			self.Number.TextColor3 = Theme.color(if Numbers.areWrong() then "Brass" else "Ivory")
		end
	end
	self.Since += dt
	if self.Pale < share then
		self.Pale = share
		self.Lost.Size = UDim2.fromScale(share, 1)
	elseif self.Pale > share and self.Since > HOLD_SECONDS then
		self.Pale = math.max(share, self.Pale - DRAIN_PER_SECOND * dt)
		self.Lost.Size = UDim2.fromScale(self.Pale, 1)
	end
end

return HealthBar
