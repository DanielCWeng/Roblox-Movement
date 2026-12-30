--!strict
-- The crown of somebody who is paying attention: five sides and five peaks, thin as if drawn with a ruler. It has no light of
-- its own; it is a line drawing in the air.

local Marble = require("./Marble")
local Pool = require("../../Fx/Pool")

local SIDES, RADIUS, PEAK, HIGH, THICK = 5, 0.72, 0.86, 0.62, 0.07
local BARS = SIDES * 3
local LIT = Color3.fromRGB(236, 190, 84)

export type Crown = { Draw: (at: CFrame?, share: number) -> (), Free: () -> () }

local Crown = {}

-- Draw(at, share): `at` is the middle of its foot, nil hides it. share: how much of the line has been drawn, 0 to 1.
-- lit: for the moment it is drawn, it is bright.
function Crown.new(lit: boolean?): Crown
	local bars: { BasePart } = {}
	for i = 1, BARS do
		bars[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if lit then LIT else Marble.Gold,
			Material = if lit then Enum.Material.Neon else Enum.Material.Metal,
		})
	end
	local function bar(i: number, from: Vector3, to: Vector3, share: number)
		-- The foot is drawn first, all the way round, then the peaks.
		local order = if i % 3 == 1 then (i + 2) / 3 else SIDES + i - math.ceil(i / 3)
		local drawn = math.clamp(share * BARS - order + 1, 0, 1)
		if drawn <= 0 then
			bars[i].CFrame = Pool.Away
			return
		end
		local way = (to - from) * drawn
		bars[i].Size = Vector3.new(THICK, THICK, way.Magnitude)
		bars[i].CFrame = CFrame.lookAlong(from + way / 2, way.Unit)
	end
	local function on(at: CFrame, turn: number, out: number, up: number): Vector3
		return at * Vector3.new(math.sin(turn) * out, up, math.cos(turn) * out)
	end
	return {
		Draw = function(at, share)
			if not at then
				for _, one in bars do
					one.CFrame = Pool.Away
				end
				return
			end
			for i = 1, SIDES do
				local a, b = i / SIDES * math.pi * 2, (i + 1) / SIDES * math.pi * 2
				local from, to = on(at, a, RADIUS, 0), on(at, b, RADIUS, 0)
				local peak = on(at, (a + b) / 2, PEAK, HIGH)
				bar(i * 3 - 2, from, to, share)
				bar(i * 3 - 1, from, peak, share)
				bar(i * 3, peak, to, share)
			end
		end,
		Free = function()
			for _, one in bars do
				Pool.give(one)
			end
		end,
	}
end

return Crown
