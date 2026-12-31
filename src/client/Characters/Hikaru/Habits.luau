--!strict
-- Habits: when nothing happens for a while he plays on somewhere else: on the ceiling. Started by his costume.

local Animator = require("../../Anim/Animator")
local Ceiling = require("./Ceiling")
local ClientTypes = require("../../ClientTypes")
local Cues = require("../../Moves/Cues")
local Patience = require("../../Anim/Patience")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

local SECONDS, LASTS = 7, 204 / 60 -- of standing around; as long as the pose
local LAYER = "Habit"

local Habits = {}

function Habits.keep(model: Model, maid: ClientTypes.Maid)
	Patience.keep(model, maid, {
		Seconds = SECONDS,
		Lasts = LASTS,
		Begin = function(body)
			local own: ClientTypes.Maid = Trove.new() :: any
			Animator.play(body, "Ceiling", LAYER, { FadeSeconds = 0.3 })
			Cues.start({ Body = body, Name = "Ceiling", At = body.Root.CFrame, Mine = false, Maid = own }, function(cue)
				Ceiling.look(cue, false)
			end)
			return function()
				Animator.stop(body, LAYER, 0.2)
				own:Clean()
			end
		end,
	})
end

return Habits
