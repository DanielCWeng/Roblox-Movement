--!strict
--[[
	TouchPlan: where the fight buttons are on a touch screen. Pure. Positions are middles, in design pixels from the lower right
	corner of the safe area, so that both thumbs find them on any phone. A player may move and resize them: Settings
	"ButtonPlaces" (thousandths of the safe area by button) and "ButtonSize".
]]

export type Spot = { X: number, Y: number, Size: number }
export type Places = { [string]: { number } } -- button -> x, y in thousandths

local LEAST = 48 -- real pixels: what a finger needs

-- Held sideways: an arc round the right thumb. The biggest one is what one presses most.
local WIDE: { [string]: Spot } = {
	M1 = { X = -132, Y = -52, Size = 90 },
	Jump = { X = -40, Y = -42, Size = 74 },
	Block = { X = -218, Y = -38, Size = 62 },
	Dash = { X = -36, Y = -122, Size = 62 },
	Skill1 = { X = -214, Y = -108, Size = 58 },
	Skill2 = { X = -198, Y = -176, Size = 58 },
	Skill3 = { X = -130, Y = -138, Size = 58 },
	Skill4 = { X = -130, Y = -206, Size = 58 },
	Special = { X = -62, Y = -192, Size = 54 },
	Lock = { X = -30, Y = -252, Size = 50 },
	Awaken = { X = -268, Y = -194, Size = 60 },
}

-- Held upright: the punches at the right thumb, the skills in a row of four above.
local TALL: { [string]: Spot } = {
	M1 = { X = -130, Y = -56, Size = 90 },
	Jump = { X = -40, Y = -46, Size = 74 },
	Block = { X = -116, Y = -138, Size = 62 },
	Dash = { X = -38, Y = -124, Size = 62 },
	Skill1 = { X = -346, Y = -208, Size = 58 },
	Skill2 = { X = -280, Y = -208, Size = 58 },
	Skill3 = { X = -214, Y = -208, Size = 58 },
	Skill4 = { X = -148, Y = -208, Size = 58 },
	Special = { X = -84, Y = -208, Size = 54 },
	Lock = { X = -27, Y = -208, Size = 50 },
	Awaken = { X = -190, Y = -140, Size = 60 },
}

local TouchPlan = {}

TouchPlan.Order = { "M1", "Jump", "Block", "Dash", "Skill1", "Skill2", "Skill3", "Skill4", "Special", "Lock", "Awaken" }

-- width, height, factor: of Kit/Shape. Returns middles in design pixels from the upper left corner.
function TouchPlan.spots(
	width: number,
	height: number,
	factor: number,
	portrait: boolean,
	size: number,
	places: Places
): { [string]: Spot }
	local plan: { [string]: Spot } = if portrait then TALL else WIDE
	local spots: { [string]: Spot } = {}
	for button, spot in plan do
		local side = math.max(spot.Size * size, LEAST / factor)
		local place = places[button]
		local x = if place then place[1] / 1000 * width else width + spot.X * size
		local y = if place then place[2] / 1000 * height else height + spot.Y * size
		spots[button] = {
			X = math.clamp(x, side / 2, width - side / 2),
			Y = math.clamp(y, side / 2, height - side / 2),
			Size = side,
		}
	end
	return spots
end

return TouchPlan
