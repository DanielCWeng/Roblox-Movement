--!strict
--[[
	SceneRules: which version of a cutscene is shown. docs/v3/CUTSCENES.md, section 3. Owner: CORE_KIT. Pure module.
	Everybody involved gets the same one, because everybody has to be free on the same tick.
]]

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

return SceneRules
