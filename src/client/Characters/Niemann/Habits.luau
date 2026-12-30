--!strict
--[[
	Habits: what he does without being asked. Confetti behind him whenever he is faster than running; a yawn and a rehearsal of his
	bow when nobody has been near for a while. Started by his costume, for every body on this client.
]]

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Glitter = require("./Glitter")
local RunService = game:GetService("RunService")

type Body = ClientTypes.Body

local AUDIENCE = 40 -- studs: nobody nearer than this, and he is bored
local PATIENCE = 6 -- seconds of standing around
local FAST = 38 -- studs a second: faster than anybody walks
local CONFETTI_EVERY = 0.03
local CLOSE = 120 -- studs to the camera

local Habits = {}

local function bodyOf(model: Model): Body?
	for _, body in Bodies.all() do
		if body.Model == model then
			return body
		end
	end
	return nil
end

local function hasAudience(body: Body): boolean
	for _, other in Bodies.all() do
		if other ~= body and other.Id > 0 and (other.Root.Position - body.Root.Position).Magnitude < AUDIENCE then
			return true
		end
	end
	return false
end

-- sign: the card in his lanyard. Its words have to be switched off by hand when somebody hides the body.
function Habits.keep(model: Model, sign: BasePart, maid: ClientTypes.Maid)
	local alone, sinceConfetti = 0, 0
	local isBored = false
	local body: Body? = nil
	maid:Connect(RunService.Heartbeat, function(dt: number)
		for _, gui in sign:GetChildren() do
			if gui:IsA("SurfaceGui") then
				gui.Enabled = sign.LocalTransparencyModifier < 0.5
			end
		end
		body = body or bodyOf(model)
		if not body then
			return
		end
		local velocity = body.Root.AssemblyLinearVelocity
		local flat = Vector3.new(velocity.X, 0, velocity.Z)
		sinceConfetti += dt
		if flat.Magnitude > FAST and sinceConfetti > CONFETTI_EVERY then
			sinceConfetti = 0
			if (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude < CLOSE then
				local heels = body.Root.Position - flat.Unit * 1.4 - Vector3.new(0, 1.9, 0)
				Glitter.confetti(CFrame.lookAlong(heels, Vector3.new(0, 1, 0) - flat.Unit), 2, 7)
			end
		end
		local isIdle = flat.Magnitude < 1
			and not Animator.isPlaying(body, "Action")
			and not Animator.isPlaying(body, "Reaction")
			and not Animator.isPlaying(body, "Scene")
			and (isBored or not Animator.isPlaying(body, "Stance"))
		alone = if isIdle then alone + dt else 0
		if isBored and not isIdle or isBored and hasAudience(body) then
			isBored, alone = false, 0
			Animator.stop(body, "Stance", 0.2)
		elseif not isBored and alone > PATIENCE then
			alone = 0
			if not hasAudience(body) then
				isBored = true
				Animator.play(body, "Bored", "Stance", { FadeSeconds = 0.4 })
			end
		end
	end)
end

return Habits
