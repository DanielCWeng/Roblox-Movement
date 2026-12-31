--!strict
--[[
	AllIn: everything she has, once. The less health is left, the harder it hits; when that has landed, the next one is an
	ordinary blow until the sisters have been knocked out. Whether it is still to come is the attribute "AllInSpent".
]]

local FightTypes = require("../../Fight/FightTypes")

type Fighter = FightTypes.Fighter

local AllIn = {}

local function extra(fighter: Fighter, params: { [string]: any }): number
	if fighter.Memory.AllInSpent then
		return 0
	end
	local left = fighter.State.hp / fighter.State.maxHp
	return params.Most * math.clamp((1 - left) / (1 - params.FullAt), 0, 1)
end

function AllIn.run(cast: FightTypes.Cast)
	local fighter = cast.Fighter
	local more = extra(fighter, cast.Params)
	cast:Say("AllIn")
	cast:Show("AllInCharge", { Share = more / cast.Params.Most })
	cast:Startup()
	more = extra(fighter, cast.Params) -- as it stands when it lands
	local hit: any = table.clone(cast.Move.Hit :: any)
	hit.Damage += more
	if #cast:Strike(hit) > 0 and more > 1 then
		fighter.Memory.AllInSpent = true
		fighter.Model:SetAttribute("AllInSpent", true)
	end
	cast:Recover()
end

return AllIn
