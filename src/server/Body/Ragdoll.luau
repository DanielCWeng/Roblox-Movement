--!strict
-- Ragdoll: falling down and getting up. Owner: CORE_FEEL. Built on Vendor/RagdollService.

local FightTypes = require("../Fight/FightTypes")

type Fighter = FightTypes.Fighter

local Ragdoll = {}

function Ragdoll.start(_fighter: Fighter, _frames: number, _escapable: boolean) end

-- Up again, with the get-up protection. Also used by the clock escape and the Simul burst.
function Ragdoll.stop(_fighter: Fighter) end

return Ragdoll
