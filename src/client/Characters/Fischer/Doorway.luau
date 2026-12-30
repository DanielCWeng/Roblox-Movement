--!strict
-- Doorway: one of his doors in the world, through its whole life: it unfolds from the floor, opens, shuts and falls flat.

local ClientTypes = require("../../ClientTypes")
local Door = require("./Door")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Sounds = require("../../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body

local CLEAR = 0.95 -- the door behind him, on his own screen: several layers, one behind the other

local Doorway = {}

-- Unfolds from the floor like scenery, and falls back flat. up: 1 it stands, 0 it lies on its back.
local function tipped(floor: CFrame, up: number): CFrame
	return floor * CFrame.new(0, 0.05, 0.4) * CFrame.Angles(math.pi / 2 * (1 - up), 0, 0) * CFrame.new(0, 0, -0.4)
end

-- One door through its whole life, in frames: up, opens, shuts, falls. at: he comes out of it towards -z.
-- Clear: the player who comes out of it has it between himself and the camera.
export type Plan = {
	Up: number,
	Opens: number,
	Wide: number,
	Shuts: number,
	Shut: number,
	Falls: number,
	Clear: boolean?,
}
function Doorway.play(body: Body, floor: CFrame, plan: Plan)
	local maid: ClientTypes.Maid = Trove.new() :: any
	local door = Door.new(workspace:FindFirstChild("Effects") :: Instance, maid)
	local fallen = false
	if plan.Clear then
		door.Fade(CLEAR)
	end
	Hands.draw(body, plan.Falls + 34, function(frame)
		local up = Look.share(frame, 0, plan.Up)
		up = 1 - (1 - up) ^ 3
		local open = Look.smooth(Look.share(frame, plan.Opens, plan.Wide))
			- Look.smooth(Look.share(frame, plan.Shuts, plan.Shut))
		local down = Look.share(frame, plan.Falls, plan.Falls + 14)
		up *= 1 - down ^ 2.4
		if down >= 1 and not fallen then
			fallen = true
			local back = (floor * CFrame.new(0, 0, 3.5)).Position
			Fx.dust(back, 5)
			Sounds.play("DoorFalls", back, { Character = "Fischer" })
		end
		-- Lying there it sinks into the floor.
		local sunk = Look.share(frame, plan.Falls + 24, plan.Falls + 34) * 0.9
		door.Place(tipped(floor, up) * CFrame.new(0, 0, -sunk), open)
	end, function()
		maid:Clean()
	end)
end

return Doorway
