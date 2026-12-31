--!strict
--[[
	FourArms: the turns of the First Board. The four arms of the old game move one after the other, always in the same order, and
	each has its own way: foot soldiers take two whole rows, the horse its bent path, the elephant everything around the square it
	comes down on, the chariot two whole files. The server strikes with it, the client draws with it, so that what lights up is
	what hits. x and z are studs from the middle of the board; z grows towards the owner's mark. Pure module.
]]

export type Rules = { Squares: number, SquareStuds: number }
export type Rect = { X: number, Z: number, Width: number, Depth: number }
-- File 1 is the lowest x, Rank 1 the lowest z. Turned: comes from the other side, or bends the other way.
export type Turn = { Arm: number, File: number, Rank: number, Turned: boolean }

local FourArms = {}

FourArms.Names = { "Foot", "Horse", "Elephant", "Chariot" }

-- The arm of the n-th turn, from 1.
function FourArms.arm(n: number): number
	return (n - 1) % #FourArms.Names + 1
end

-- The square under this spot.
function FourArms.square(rules: Rules, x: number, z: number): (number, number)
	local half = rules.Squares / 2
	local function of(value: number): number
		return math.clamp(math.floor(value / rules.SquareStuds + half) + 1, 1, rules.Squares)
	end
	return of(x), of(z)
end

-- The middle of a square; halves lie on the line between two.
function FourArms.middle(rules: Rules, file: number, rank: number): (number, number)
	local half = (rules.Squares + 1) / 2
	return (file - half) * rules.SquareStuds, (rank - half) * rules.SquareStuds
end

-- The turn that catches whoever stands on this square, moved so that all of it is on the board.
function FourArms.plan(rules: Rules, n: number, file: number, rank: number, turned: boolean): Turn
	local arm, last = FourArms.arm(n), rules.Squares
	if arm == 1 then
		rank = math.clamp(rank, 1, last - 1)
	elseif arm == 2 then
		file = if turned then math.clamp(file, 2, last) else math.clamp(file, 1, last - 1)
		rank = math.clamp(rank, 1, last - 2)
	elseif arm == 3 then
		file, rank = math.clamp(file, 2, last - 1), math.clamp(rank, 2, last - 1)
	else
		file = math.clamp(file, 1, last - 1)
	end
	return { Arm = arm, File = file, Rank = rank, Turned = turned }
end

local function rect(rules: Rules, fromFile: number, toFile: number, fromRank: number, toRank: number): Rect
	local x, z = FourArms.middle(rules, (fromFile + toFile) / 2, (fromRank + toRank) / 2)
	return {
		X = x,
		Z = z,
		Width = (toFile - fromFile + 1) * rules.SquareStuds,
		Depth = (toRank - fromRank + 1) * rules.SquareStuds,
	}
end

-- What this turn strikes: one or two rectangles that don't overlap.
function FourArms.rects(rules: Rules, turn: Turn): { Rect }
	local file, rank, all = turn.File, turn.Rank, rules.Squares
	if turn.Arm == 1 then
		return { rect(rules, 1, all, rank, rank + 1) }
	elseif turn.Arm == 2 then
		-- Two squares on and one to the side; the square it lands on is the bent one.
		local side = if turn.Turned then file - 1 else file + 1
		return { rect(rules, file, file, rank, rank + 2), rect(rules, side, side, rank, rank) }
	elseif turn.Arm == 3 then
		return { rect(rules, file - 1, file + 1, rank - 1, rank + 1) }
	end
	return { rect(rules, file, file + 1, 1, all) }
end

-- Does it strike a body that stands here? radius: how wide the body is.
function FourArms.strikes(rules: Rules, turn: Turn, x: number, z: number, radius: number): boolean
	for _, area in FourArms.rects(rules, turn) do
		if math.abs(x - area.X) <= area.Width / 2 + radius and math.abs(z - area.Z) <= area.Depth / 2 + radius then
			return true
		end
	end
	return false
end

return FourArms
