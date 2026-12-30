--!strict
--[[
	SceneRules: which version of a cutscene is shown, and when it lets everybody go. docs/v3/CUTSCENES.md, section 3. Pure
	module.
	Everybody involved gets the same one, because everybody has to be free on the same tick.
]]

local Types = require("../Types")

export type Situation = {
	Settings: { string }, -- of the players who would be locked: "Full", "Short", "Off"
	Victims: number,
	NewToSomebody: boolean, -- a victim hasn't seen it in this session
	SinceFull: number, -- seconds since the caster's last full one of this scene
	IsFinisher: boolean,
	SinceFullFinisher: number,
	InDuel: boolean,
	DecidesDuel: boolean,
}

export type Limits = { FullAgainAfterSeconds: number, FullFinisherEverySeconds: number }

local SceneRules = {}

function SceneRules.isFull(s: Situation, limits: Limits): boolean
	for _, setting in s.Settings do
		if setting ~= "Full" then
			return false
		end
	end
	if s.InDuel then
		return s.IsFinisher and s.DecidesDuel
	elseif s.IsFinisher and s.SinceFullFinisher < limits.FullFinisherEverySeconds then
		return false
	elseif s.Victims > 0 and not s.NewToSomebody then
		return false
	end
	return s.SinceFull > limits.FullAgainAfterSeconds
end

--[[
	Seconds into the scene from which on everybody can act: the moment the player gets the camera back. The last shot only
	brings it home. The usual lengths of that shot are in the config; a scene that ends otherwise has a mark called Return.
]]
function SceneRules.returnAt(timing: Types.SceneTiming, short: boolean, usual: { [string]: number }): number
	if timing.Cut then
		return timing.Marks.Return or (timing.Full - usual.Cut)
	elseif short then
		return timing.ShortMarks.Return or (timing.Short - usual.Short)
	end
	return timing.Marks.Return or (timing.Full - usual.Full)
end

return SceneRules
