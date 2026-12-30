--!strict
--[[
	Foresight: awakened he sees what the others are about to play: a thin arrow on the floor from each of them, as long as
	their move reaches, from so many frames before it lands. Only on his own screen.
]]

local Bodies = require("../../Bodies")
local Casts = require("../../Moves/Casts")
local ClientTypes = require("../../ClientTypes")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local MoveReach = require("@game/ReplicatedStorage/Shared/Core/MoveReach")
local RunService = game:GetService("RunService")

type Body = ClientTypes.Body

local NEAR = 70 -- studs from him: nobody farther off matters
local LONGEST = 45 -- studs of an arrow
local AFTER = 3 -- frames it stays when the move has landed

local Foresight = {}

-- From where to where a move of this body will hit, and how soon: 0 far off, 1 now. nil: nothing to be seen.
local function plan(body: Body, frames: number): (Vector3?, Vector3?, number)
	local playing = Casts.of(body)
	if not playing then
		return nil, nil, 0
	end
	local left = playing.Move.Startup + 1 - Casts.frame(playing)
	local reach = math.min(LONGEST, MoveReach.of(playing.Move))
	if left > frames or left < -AFTER or reach <= 0 then
		return nil, nil, 0
	end
	local feet = Hands.feet(body) + Vector3.new(0, 0.16, 0)
	local way = Look.flat(body.Root.CFrame.LookVector)
	return feet + way * 1.2, feet + way * math.max(3, reach), 1 - math.max(0, left) / frames
end

function Foresight.run(own: Body, frames: number, maid: ClientTypes.Maid)
	local arrows: { [Body]: Look.Arrow } = {}
	maid:Connect(RunService.RenderStepped, function()
		local here = own.Root.Position
		local seen: { [Body]: boolean } = {}
		for _, body in Bodies.all() do
			if body ~= own and (body.Root.Position - here).Magnitude < NEAR then
				local from, to, soon = plan(body, frames)
				if from and to then
					seen[body] = true
					arrows[body] = arrows[body] or Look.arrow(Look.Amber)
					arrows[body].Place(from, to, 0.14 + 0.34 * soon ^ 2)
				end
			end
		end
		for body, arrow in arrows do
			if not seen[body] then
				arrows[body] = nil
				arrow.Give()
			end
		end
	end)
	maid:Add(function()
		for _, arrow in arrows do
			arrow.Give()
		end
	end)
end

return Foresight
