--!strict
--[[
	Ceiling: there is a board up there, and he is the only one who sees it. Arrows appear over his head and are gone, faster
	and faster, until three of them take, take, take. Frames follow the pose "Ceiling".
]]

local ClientTypes = require("../../ClientTypes")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Speech = require("../../Moves/Speech")

type Cue = ClientTypes.Cue
type Line = {
	Arrow: Look.Arrow,
	From: Vector3,
	To: Vector3,
	Born: number,
	Lives: number,
	Wide: number,
	Takes: boolean,
	Heard: boolean,
}

local FRAMES = 204
local FIRST, THOUGHTS = 22, 11 -- the first arrow; how many he tries
local SAYS = 100 -- and from here on he says it out loud
local TAKES: { { any } } = { { 102, -2, 0.4, -0.8, -0.7 }, { 111, -0.8, -0.7, 0.7, 0.5 }, { 120, 0.7, 0.5, 2.1, -0.4 } } -- frame, from, to
local GONE = 142
-- The board hangs over his head, tilted down to him, so that others can read it, too.
local PLANE = CFrame.new(0, 4.7, -1.5) * CFrame.Angles(math.rad(24), 0, 0)

local Ceiling = {}

local function thoughts(): { Line }
	local random = Random.new(9)
	local lines: { Line } = {}
	local born = FIRST
	for i = 1, THOUGHTS do
		local file, rank = random:NextInteger(-3, 3), random:NextInteger(-1, 1)
		local turn = random:NextInteger(0, 7) * math.pi / 4
		table.insert(lines, {
			Arrow = Look.arrow(if i % 3 == 0 then Look.Paper else Look.Mint),
			From = Vector3.new(file * 0.7, rank * 0.7, 0),
			To = Vector3.new(file * 0.7 + math.cos(turn) * 1.3, rank * 0.7 + math.sin(turn) * 1.3, 0),
			Born = born,
			Lives = 26 - i,
			Wide = 0.09,
			Takes = false,
			Heard = false,
		})
		born += 9 - i // 3
	end
	for _, one in TAKES do
		table.insert(lines, {
			Arrow = Look.arrow(Look.Amber),
			From = Vector3.new(one[2], one[3], 0),
			To = Vector3.new(one[4], one[5], 0),
			Born = one[1],
			Lives = GONE - one[1],
			Wide = 0.17,
			Takes = true,
			Heard = false,
		})
	end
	return lines
end

-- aloud: as an emote he says it. While he only waits for somebody, his lips move and that's all.
function Ceiling.look(cue: Cue, aloud: boolean)
	local lines = thoughts()
	for _, line in lines do
		cue.Maid:Add(line.Arrow.Give)
	end
	local root = cue.Body.Root
	cue.Maid:Add(Hands.draw(cue.Body, FRAMES, function(frame)
		local plane = root.CFrame * CFrame.new(0, -root.Size.Y / 2, 0) * PLANE
		for _, line in lines do
			local age = frame - line.Born
			if age <= 0 or age >= line.Lives then
				line.Arrow.Hide()
				continue
			end
			if not line.Heard then
				line.Heard = true
				Look.sound(
					if line.Takes then "Click" else "Scribble",
					root,
					{ Volume = if line.Takes then 0.8 else 0.3, Pitch = if line.Takes then 0.9 else 1.3 }
				)
			end
			local grown = math.min(1, age / 4)
			local thin = math.clamp((line.Lives - age) / 6, 0, 1)
			local jump = if line.Takes then 1 + math.max(0, 1 - age / 6) else 1
			line.Arrow.Place(plane * line.From, plane * line.From:Lerp(line.To, grown), line.Wide * thin * jump)
		end
	end))
	if aloud then
		cue:Wait(SAYS)
		Speech.line(cue.Body, "Ceiling")
		cue:Wait(FRAMES - SAYS)
	else
		cue:Wait(FRAMES)
	end
end

return Ceiling
