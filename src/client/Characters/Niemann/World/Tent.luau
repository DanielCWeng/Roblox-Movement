--!strict
--[[
	Tent: what the show is from outside: a round top in stripes of violet and gold, with light bulbs along the edge, a flag, and
	on four sides a sign with the four round lamps. It stands up and falls open like the petals of a flower.
]]

local Build = require("../../../Model/Build")
local Glitter = require("../Glitter")
local Lamps = require("./Lamps")
local Marquee = require("../Marquee")
local Sign = require("../Sign")

type Piece = { Part: BasePart, Column: number, Offset: CFrame, Order: number }
export type Tent = {
	Draw: (at: CFrame, share: number, keep: number?) -> (), -- share: 0 flat on the ground, 1 closed. keep: how much is left of it
	Lamps: { Lamps.Lamps },
	Words: { TextLabel },
	Bulbs: { BasePart },
}

local STRIPES = { Color3.fromRGB(98, 58, 178), Color3.fromRGB(255, 200, 84) }
local OPEN = math.rad(116) -- how far a petal falls outwards
local INWARDS = math.rad(88)
local WALL, PEAK = 0.5, 1.42 -- heights, as shares of the radius
local TIERS = 4
local THICK = 0.6

local Tent = {}

-- away: so many petals left and right of the front one fall inwards, for a camera that stands close in front of the tent.
function Tent.new(parent: Instance, radius: number, simple: boolean, away: number?): Tent
	local columns = if simple then 16 else 24
	local pieces: { Piece } = {}
	local tent: Tent = { Draw = nil :: any, Lamps = {}, Words = {}, Bulbs = {} }
	-- offset: seen from the foot of the column, whose -z points outwards.
	local function add(column: number, size: Vector3, offset: CFrame, color: Color3, options: Build.Options?): BasePart
		local o: any = options or {}
		o.Anchored, o.Shadow = true, false
		local part = Build.part(o.Shape or "Block", size, CFrame.identity, color, o)
		part.Parent = parent
		table.insert(pieces, {
			Part = part,
			Column = column,
			Offset = offset,
			Order = (#pieces * 0.618034) % 1,
		})
		return part
	end
	local function width(r: number): number
		return 2 * r * math.tan(math.pi / columns) + 0.05
	end
	local wall, peak = radius * WALL, radius * PEAK
	for i = 1, columns do
		local color = STRIPES[i % 2 + 1]
		add(i, Vector3.new(width(radius), wall, THICK), CFrame.new(0, wall / 2, 0), color)
		-- The roof: hangs through a little, so it is steeper at the top.
		local r, y = radius * 1.04, wall
		for tier = 1, TIERS do
			local inner = radius * 1.04 * (1 - tier / TIERS) + 0.3
			local share = 1 - inner / (radius * 1.04)
			local above = wall + (peak - wall) * (share * 0.72 + share * share * 0.28)
			local long = math.sqrt((r - inner) ^ 2 + (above - y) ^ 2)
			add(
				i,
				Vector3.new(width((r + inner) / 2 + 0.6), THICK, long + 0.3),
				CFrame.new(0, (y + above) / 2, radius - (r + inner) / 2)
					* CFrame.Angles(-math.atan2(above - y, r - inner), 0, 0),
				color
			)
			r, y = inner, above
		end
		-- The scalloped edge, the other colour, and a bulb on it.
		add(
			i,
			Vector3.new(width(radius) * 0.92, 1.7, 0.4),
			CFrame.new(0, wall - 0.9, -radius * 0.05),
			STRIPES[(i + 1) % 2 + 1]
		)
		if not simple or i % 2 == 0 then
			table.insert(
				tent.Bulbs,
				add(
					i,
					Vector3.one * 0.9,
					CFrame.new(0, wall - 2, -radius * 0.06),
					Marquee.Lit,
					{ Shape = "Ball" } :: any
				)
			)
		end
	end
	for wing = 0, 3 do
		local column = wing * columns / 4 + 1
		local at = CFrame.new(0, wall + 3.4, -radius * 0.02)
		add(column, Vector3.new(16.6, 8, 0.8), at * CFrame.new(0, 0, 0.5), Glitter.Gold)
		local board = add(column, Vector3.new(15.8, 7.2, 0.6), at, Glitter.Night)
		table.insert(
			tent.Words,
			Sign.write(board, "ROUND 1", Marquee.Lit, {
				Glow = 1.6,
				At = UDim2.fromScale(0.5, 0.26),
				Fill = UDim2.fromScale(0.9, 0.42),
			})
		)
		table.insert(
			tent.Lamps,
			Lamps.new(4, 2.9, 3.7, function(size, offset, color, options)
				return add(column, size, at * CFrame.new(0, -1.5, -0.4) * offset, color, options)
			end)
		)
		for _, place in Marquee.edge(16.2, 7.6, if simple then 4 else 2) do
			table.insert(
				tent.Bulbs,
				add(
					column,
					Vector3.one * 0.6,
					at * place * CFrame.new(0, 0, -0.1),
					Marquee.Lit,
					{ Shape = "Ball" } :: any
				)
			)
		end
	end
	local pole = Build.part("Block", Vector3.new(0.4, 5, 0.4), CFrame.identity, Glitter.Ivory, { Anchored = true })
	local flag = Build.part("Wedge", Vector3.new(0.2, 2.2, 4), CFrame.identity, Glitter.Raspberry, { Anchored = true })
	pole.Parent, flag.Parent = parent, parent

	function tent.Draw(at, share, keep)
		local parts, frames = {}, {}
		for _, piece in pieces do
			local turn = (piece.Column - 1) / columns * math.pi * 2
			-- One petal after the other, twice round.
			local own = math.clamp(share * 1.5 - (piece.Column * 5 % columns) / columns * 0.5, 0, 1)
			own = own * own * (3 - 2 * own)
			local foot = at * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -radius)
			local fromFront = math.min(piece.Column - 1, columns + 1 - piece.Column)
			local open = if away and fromFront <= away then -INWARDS else OPEN
			table.insert(parts, piece.Part)
			table.insert(frames, foot * CFrame.Angles(-open * (1 - own), 0, 0) * piece.Offset)
			piece.Part.Transparency = if piece.Order <= (keep or 1) then piece.Part.Transparency else 1
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		local up = math.clamp((share - 0.8) * 5, 0, 1)
		local top = at * CFrame.new(0, peak * up + 1.5, 0)
		pole.CFrame, flag.CFrame = top, top * CFrame.new(0, 1.4, 2.2)
		pole.Transparency, flag.Transparency = 1 - up, 1 - up
	end
	return tent
end

-- What the signs say: the round that is on, and how the others ended.
function Tent.tell(tent: Tent, shows: string, blink: boolean)
	local round = shows:find("R", 1, true) or #(shows:gsub("%-", ""))
	for i, lamps in tent.Lamps do
		Lamps.show(lamps, shows, blink)
		tent.Words[i].Text = `ROUND {math.max(1, round)}`
	end
end

function Tent.say(tent: Tent, words: string)
	for _, label in tent.Words do
		label.Text = words
	end
end

function Tent.run(tent: Tent, step: number)
	for i, bulb in tent.Bulbs do
		Marquee.light(bulb, true, if (i + step) % 3 == 0 then 1 else 0)
	end
end

return Tent
