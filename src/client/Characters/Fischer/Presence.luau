--!strict
--[[
	Presence: what one notices of him without looking. His shoes: leather on wood, the only steps in the game that are heard
	from 40 studs away, also while nobody can see him, and then with a little dust. And his dashes: he is seen through a gap
	that closes, as if there had been a door.
]]

local RunService = game:GetService("RunService")

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local Casts = require("../../Moves/Casts")
local ClientTypes = require("../../ClientTypes")
local Cut = require("./Cut")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Sounds = require("../../Sound/Sounds")

local WALK_STEP, RUN_STEP = 4.7, 7.6 -- studs from one step to the next
local RUNS_FROM = 23 -- studs/s
local WALKS_FROM = 3
local LEVEL = 9 -- studs/s up or down: more than that is a jump
local DASH_FROM = 36 -- studs/s: with a pose of his own and without a move, that can only be a dash
local QUIET_OWN = 0.45 -- his own steps are right under the camera

local Presence = {}

local function gap(at: Vector3)
	Cut.open(at - Vector3.new(0, 2.9, 0), at + Vector3.new(0, 3.4, 0), 1.9, 0.24)
end

local function follow(body: ClientTypes.Body, maid: ClientTypes.Maid)
	local last = body.Root.Position
	local walked, isLeft, wasDashing = 0, false, false
	maid:Connect(RunService.Heartbeat, function(dt)
		local now = body.Root.Position
		local way = now - last
		last = now
		if way.Magnitude > 12 or dt <= 0 then
			return -- put somewhere else
		end
		local level = Vector3.new(way.X, 0, way.Z).Magnitude
		local speed = level / dt
		local isDashing = speed > DASH_FROM and Animator.isPlaying(body, "Action") and not Casts.of(body)
		if isDashing and not wasDashing then
			gap(now - way)
			Fx.afterimage(body, Look.White, 0.1)
		end
		wasDashing = isDashing
		if speed < WALKS_FROM or math.abs(way.Y) / dt > LEVEL or isDashing then
			return
		end
		walked += level
		if walked >= (if speed > RUNS_FROM then RUN_STEP else WALK_STEP) then
			walked, isLeft = 0, not isLeft
			local isHidden = body.Model:GetAttribute("Hidden") == true
			Sounds.play(if isLeft then "StepLeft" else "StepRight", Hands.feet(body), {
				Character = "Fischer",
				Volume = if body.IsLocal then QUIET_OWN else 1,
			})
			if isHidden then
				Fx.dust(Hands.feet(body), 1.6)
			end
		end
	end)
end

-- Only for fighters: mannequins and doubles have no steps. The body is known a moment after it is dressed.
function Presence.begin(model: Model, maid: ClientTypes.Maid)
	local waiting: RBXScriptConnection
	waiting = RunService.Heartbeat:Connect(function()
		for _, body in Bodies.all() do
			if body.Model == model then
				waiting:Disconnect()
				if body.Id > 0 then
					follow(body, maid)
				end
				return
			end
		end
	end)
	maid:Add(function()
		waiting:Disconnect()
	end)
end

return Presence
