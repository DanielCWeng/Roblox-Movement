--!strict
-- Habits: when nothing happens for a while there may be a crumb. Started by its costume.

local Animator = require("../../Anim/Animator")
local ClientTypes = require("../../ClientTypes")
local Patience = require("../../Anim/Patience")

local SECONDS, LASTS = 6, 1.1 -- of standing around; as long as the pose
local LAYER = "Habit"

local Habits = {}

function Habits.keep(model: Model, maid: ClientTypes.Maid)
	Patience.keep(model, maid, {
		Seconds = SECONDS,
		Lasts = LASTS,
		Begin = function(body)
			Animator.play(body, "PecksCrumb", LAYER, { FadeSeconds = 0.2 })
			return function()
				Animator.stop(body, LAYER, 0.2)
			end
		end,
	})
end

return Habits
