--!strict
-- Grabs: one fighter holds another. Owner: CORE_KIT. The victim's body belongs to the server while it is held.

local FightTypes = require("./FightTypes")

local Grabs = {}

-- Holds until release, or until either of them leaves, dies or is hit by a third fighter. offset is from the holder's
-- root. Pose names a pose in the holder's Poses module that is played on the victim.
function Grabs.hold(_cast: FightTypes.Cast, _victim: FightTypes.Fighter, _offset: CFrame, _pose: string?): boolean
	return false
end

function Grabs.release(_cast: FightTypes.Cast, _victim: FightTypes.Fighter) end

return Grabs
