--!strict
--[[
	OwnDash: the own dash as it runs here. A front dash turns into its strike when it arrives. Which dash a press
	is comes from DashTries; Predict starts it.
]]

local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local DashTries = require("./DashTries")
local Motion = require("./Motion")
local Movement = require("./Movement")
local Own = require("./Own")
local OwnCast = require("./OwnCast")

local Feel = Config.Feel
local FPS = Feel.FPS

local OwnDash = {}

function OwnDash.start(kind: string, direction: Vector3, seq: number)
	OwnCast.drop()
	Own.Blocking = false
	local kept = 0
	if Movement.isAirborne() then
		kept = Motion.speed():Dot(direction) -- off a cord: the swing goes on in the dash
		Own.AirDashes += 1
	end
	if Feel.Dash[kind].IFrames then
		Own.defend(seq)
	end
	local own: Own.Dash = { Kind = kind, Seq = seq, StartedAt = Own.time(), Arrived = false }
	Own.Dash = own
	local numbers = Feel.Dash[kind]
	local path = DashTries.dashPath(kind, kept)
	Motion.carry(path, direction, {
		Ended = function(reason)
			own.Arrived = true
			if reason == "Replaced" and Own.Dash == own then
				Own.Dash = nil
			end
		end,
	})
	Camera.kick(
		if kind == "Side" or kind == "Back" then Feel.Camera.SideDashFov else Feel.Camera.FrontDashFov,
		numbers.Frames / FPS
	)
end

-- Every frame. strike: starts the blow at the end of a front dash.
function OwnDash.step(strike: (seq: number) -> ())
	local own = Own.Dash
	if not own then
		return
	end
	local frame = (Own.time() - own.StartedAt) * FPS + 1
	if own.Kind == "Front" then
		if own.Arrived and frame >= Feel.Dash.Front.MinFrames then
			Own.Dash = nil
			strike(own.Seq)
		end
	elseif own.Arrived then
		Own.Dash = nil
	end
end

-- Hit, held or refused.
function OwnDash.drop()
	local own = Own.Dash
	if own then
		Own.Dash = nil
		if not own.Arrived then
			Motion.stop()
		end
	end
end

return OwnDash
