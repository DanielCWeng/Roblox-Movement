--!strict
--[[
	Habits: what he does without being asked. Confetti behind him whenever he is faster than running; a yawn and a rehearsal of his
	bow when nobody has been near for a while. Started by his costume, for every body on this client.
]]

local RunService = game:GetService("RunService")

local Animator = require("../../Anim/Animator")
local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Glitter = require("./Glitter")
local Patience = require("../../Anim/Patience")

type Body = ClientTypes.Body

local AUDIENCE = 40 -- studs: nobody nearer than this, and he is bored
local PATIENCE = 6 -- seconds of standing around
local FAST = 38 -- studs a second: faster than anybody walks
local CONFETTI_EVERY = 0.03
local CLOSE = 120 -- studs to the camera
local LAYER = "Habit"

local Habits = {}

local function confetti(model: Model, maid: ClientTypes.Maid)
	local since = 0
	maid:Connect(RunService.Heartbeat, function(dt: number)
		since += dt
		local body = if since > CONFETTI_EVERY then Bodies.of(model) else nil
		if not body then
			return
		end
		local velocity = body.Root.AssemblyLinearVelocity
		local flat = Vector3.new(velocity.X, 0, velocity.Z)
		if flat.Magnitude > FAST then
			since = 0
			if (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude < CLOSE then
				local heels = body.Root.Position - flat.Unit * 1.4 - Vector3.new(0, 1.9, 0)
				Glitter.confetti(CFrame.lookAlong(heels, Vector3.new(0, 1, 0) - flat.Unit), 2, 7)
			end
		end
	end)
end

-- sign: the card in his lanyard. Its words have to be switched off by hand when somebody hides the body.
function Habits.keep(model: Model, sign: BasePart, maid: ClientTypes.Maid)
	maid:Connect(RunService.Heartbeat, function()
		for _, gui in sign:GetChildren() do
			if gui:IsA("SurfaceGui") then
				gui.Enabled = sign.LocalTransparencyModifier < 0.5
			end
		end
	end)
	confetti(model, maid)
	Patience.keep(model, maid, {
		Seconds = PATIENCE,
		Alone = AUDIENCE,
		Begin = function(body)
			Animator.play(body, "Bored", LAYER, { FadeSeconds = 0.4 })
			return function()
				Animator.stop(body, LAYER, 0.2)
			end
		end,
	})
end

return Habits
