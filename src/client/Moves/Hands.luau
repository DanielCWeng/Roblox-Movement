--!strict
--[[
	Hands: for effects that follow a body: where its hands are, and pictures drawn on its own time, so that hitstop and slow
	motion hold them too. Owner: CORE_KIT.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Timeline = require("../Fx/Timeline")

type Body = ClientTypes.Body

local Hands = {}

function Hands.limb(body: Body, name: string): BasePart
	return (body.Model:FindFirstChild(name) :: BasePart?) or body.Root
end

-- side: "Left" or "Right". The middle of the hand.
function Hands.at(body: Body, side: string): Vector3
	return Hands.limb(body, side .. "Hand").Position
end

function Hands.between(body: Body): Vector3
	return (Hands.at(body, "Left") + Hands.at(body, "Right")) / 2
end

function Hands.feet(body: Body): Vector3
	return body.Root.Position - Vector3.new(0, body.Humanoid.HipHeight + body.Root.Size.Y / 2, 0)
end

-- Calls draw(frame, t) in every picture for so many frames of the body's time; frame counts from 0, t from 0 to 1.
function Hands.draw(body: Body, frames: number, draw: (frame: number, t: number) -> (), over: (() -> ())?): () -> ()
	return Timeline.add(
		frames / 60,
		function(t)
			draw(t * frames, t)
		end,
		over,
		0,
		function()
			return Bodies.time(body)
		end
	)
end

return Hands
