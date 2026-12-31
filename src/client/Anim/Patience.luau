--!strict
--[[
	Patience: what a character does when it has been standing around for a while: nothing else plays, it doesn't move. For
	every body on this client, started by the costume.
]]

local RunService = game:GetService("RunService")

local Animator = require("./Animator")
local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")

type Body = ClientTypes.Body

export type Habit = {
	Seconds: number, -- of standing around until it begins
	Begin: (Body) -> () -> (), -- returns how it is broken off
	Lasts: number?, -- seconds; nil: until something happens
	Alone: number?, -- studs within which nobody may be
}

local BUSY = { "Action", "Reaction", "Scene" }
local STILL = 1 -- studs a second

local Patience = {}

local function isBusy(body: Body): boolean
	for _, layer in BUSY do
		if Animator.isPlaying(body, layer) then
			return true
		end
	end
	local velocity = body.Root.AssemblyLinearVelocity
	return Vector3.new(velocity.X, 0, velocity.Z).Magnitude > STILL or body.Model:GetAttribute("Emote") ~= nil
end

local function hasCompany(body: Body, within: number): boolean
	for _, other in Bodies.all() do
		if other ~= body and other.Id > 0 and (other.Root.Position - body.Root.Position).Magnitude < within then
			return true
		end
	end
	return false
end

function Patience.keep(model: Model, maid: ClientTypes.Maid, habit: Habit)
	local waited, lasted = 0, 0
	local ends: (() -> ())? = nil
	local body: Body? = nil
	local function stop()
		local own = ends
		ends, waited, lasted = nil, 0, 0
		if own then
			own()
		end
	end
	maid:Add(stop)
	maid:Connect(RunService.Heartbeat, function(dt: number)
		body = body or Bodies.of(model)
		if not body then
			return
		end
		local disturbed = isBusy(body) or (habit.Alone ~= nil and hasCompany(body, habit.Alone))
		if ends then
			lasted += dt
			if disturbed or (habit.Lasts and lasted > habit.Lasts) then
				stop()
			end
		elseif disturbed or Animator.isPlaying(body, "Stance") then
			waited = 0
		else
			waited += dt
			if waited > habit.Seconds then
				ends = habit.Begin(body)
			end
		end
	end)
end

return Patience
