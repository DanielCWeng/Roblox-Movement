--!strict
-- GiantSlayer: she hits harder whoever has more health than she has. The sign over them is drawn by her own client.

local FightTypes = require("../../Fight/FightTypes")
local Slayer = require("@game/ReplicatedStorage/Shared/Core/Slayer")

local GiantSlayer = {}

function GiantSlayer.sharpen(fighter: FightTypes.Fighter, blow: FightTypes.Blow)
	local rules: any = fighter.Character.Passive.Params
	blow.Damage *= 1 + Slayer.bonus(rules, fighter.State.hp, blow.Victim.State.hp)
end

return GiantSlayer
