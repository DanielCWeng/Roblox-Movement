--!strict
--[[
	Push: everything that moves a body on the server's order. Owner: CORE_FEEL.
	For a player it is a Body message that the player's own client carries out; for a dummy the server does it.
	Nothing else in the game sets a velocity.
]]

local FightTypes = require("../Fight/FightTypes")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

local Push = {}

-- Up and away, landing after launch.Distance studs, in a ragdoll of at least downFrames.
function Push.launch(_victim: Fighter, _direction: Vector3, _launch: Types.Launch, _downFrames: number) end

-- Along the ground, standing.
function Push.slide(_victim: Fighter, _direction: Vector3, _studs: number, _frames: number) end

-- A Move.Motion entry, for the fighter who does the move. The client already started it; this is the check's copy.
function Push.motion(_fighter: Fighter, _motion: Types.Motion, _direction: Vector3) end

-- Drops everything that is moving this fighter.
function Push.stop(_fighter: Fighter) end

return Push
