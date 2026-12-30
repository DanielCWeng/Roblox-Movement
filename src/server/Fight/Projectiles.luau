--!strict
-- Projectiles: things that fly. Owner: CORE_KIT. Flown on the server as math, drawn by every client from the same start.

local FightTypes = require("./FightTypes")

local Projectiles = {}

function Projectiles.shoot(_cast: FightTypes.Cast, _shot: FightTypes.Shot) end

-- No Comment sends it back: new owner, new direction, damage as before.
function Projectiles.reflect(_shot: FightTypes.Shot, _by: FightTypes.Fighter, _direction: Vector3) end

function Projectiles.step(_dt: number) end

return Projectiles
