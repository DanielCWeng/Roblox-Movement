--!strict
--[[
	Cord: the red thread from one of her reels to wherever it is caught. Taut it is one straight line; thrown it still has waves
	in it, which run out towards the end. Two thin parts for each piece: the thread and a light edge, so that it can be seen
	against a red wall and against the sky.
]]

local Look = require("./Look")
local Pool = require("../../Fx/Pool")

export type Cord = {
	-- slack: studs of the waves; 0 = taut. phase: where they are.
	Place: (from: Vector3, to: Vector3, slack: number, phase: number?) -> (),
	Hide: () -> (),
	Give: () -> (),
}

local PIECES = 7

local Cord = {}

function Cord.new(width: number, color: Color3?): Cord
	local parts: { BasePart } = {}
	for i = 1, PIECES do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color or Look.Red })
	end
	local edge =
		Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Thread, Material = Enum.Material.Neon })
	local function hide()
		for _, part in parts do
			part.CFrame = Pool.Away
		end
		edge.CFrame = Pool.Away
	end
	local function piece(part: BasePart, a: Vector3, b: Vector3)
		local way = b - a
		local long = way.Magnitude
		if long < 0.05 then
			part.CFrame = Pool.Away
			return
		end
		part.Size = Vector3.new(width, width, long + width * 0.5)
		part.CFrame = CFrame.lookAlong(a + way / 2, way.Unit)
	end
	return {
		Place = function(from, to, slack, phase)
			local way = to - from
			local far = way.Magnitude
			if far < 0.2 then
				hide()
				return
			end
			if slack < 0.05 then
				piece(parts[1], from, to)
				for i = 2, PIECES do
					parts[i].CFrame = Pool.Away
				end
				edge.Size = Vector3.new(width * 0.4, width * 0.4, far)
				edge.CFrame = CFrame.lookAlong(from + way / 2 + Vector3.new(0, width * 0.6, 0), way.Unit)
				return
			end
			edge.CFrame = Pool.Away
			local side = way:Cross(Vector3.yAxis)
			side = if side.Magnitude > 0.01 then side.Unit else Vector3.xAxis
			local up = side:Cross(way).Unit
			local before = from
			for i, part in parts do
				local share = i / PIECES
				local swell = math.sin(share * math.pi) * slack
				local turn = share * 9 + (phase or 0)
				local here = from + way * share + side * math.sin(turn) * swell + up * math.cos(turn) * swell * 0.7
				piece(part, before, if i == PIECES then to else here)
				before = here
			end
		end,
		Hide = hide,
		Give = function()
			for _, part in parts do
				Pool.give(part)
			end
			Pool.give(edge)
		end,
	}
end

return Cord
