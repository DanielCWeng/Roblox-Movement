--!strict
--[[
	SceneRules: which version of a cutscene is shown, and when it lets everybody go. docs/v3/CUTSCENES.md, section 3. Pure
	module.
	Everybody involved gets the same one, because everybody has to be free on the same tick.
]]

local Types = require("../Types")

export type Viewer = { Setting: string, IsNew: boolean } -- IsNew: hasn't had it in full in this session
export type Situation = {
	Viewers: { Viewer }, -- the players who would be locked
	SinceFull: number, -- seconds since the caster's last full one of this scene
	DecidesDuel: boolean, -- the finisher that ends a duel
}

export type Limits = { FullAgainAfterSeconds: number }

local SceneRules = {}

function SceneRules.isFull(s: Situation, limits: Limits): boolean
	local isNew, isWanted = false, #s.Viewers > 0
	for _, viewer in s.Viewers do
		if viewer.Setting == "Short" or viewer.Setting == "Off" then
			return false
		end
		isNew = isNew or viewer.IsNew
		isWanted = isWanted and (viewer.Setting == "Always" or viewer.IsNew)
	end
	-- Whoever meets one stranger after the other would sit through the same scene again and again.
	return isWanted or s.DecidesDuel or (isNew and s.SinceFull > limits.FullAgainAfterSeconds)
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
