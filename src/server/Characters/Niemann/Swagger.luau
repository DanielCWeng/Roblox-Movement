--!strict
-- Swagger: three steps with nowhere to be. The next skills come out quicker, for a few seconds.

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")

type Fighter = FightTypes.Fighter
type Quick = { Left: number, Until: number, Share: number }

local Swagger = {}

local function tell(fighter: Fighter, quick: Quick?)
	fighter.Memory.Quick = quick
	fighter.Model:SetAttribute("Swagger", if quick then quick.Left else nil)
end

function Swagger.run(cast: FightTypes.Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	cast:Wait(cast.Move.Active)
	tell(fighter, {
		Left = params.Skills,
		Until = Fighters.time(fighter) + params.KeepsSeconds,
		Share = params.StartupMultiplier,
	})
	cast:Recover()
end

function Swagger.starting(fighter: Fighter, cast: FightTypes.Cast)
	local quick: Quick? = fighter.Memory.Quick
	local move = cast.Move
	if not quick or MoveClass.of(cast.MoveId) == "M1" or move.Kind == "Swagger" or move.Kind == "Domain" then
		return
	end
	local startup = math.floor(move.Startup * quick.Share + 0.5)
	if move.Motion then
		-- The body is carried on the frames in the data, on his own screen too. Only the hitting may begin earlier.
		local gained = move.Startup - startup
		move.Active += gained
		move.Recovery = math.max(1, move.Recovery - gained)
	end
	move.Startup = startup
	quick.Left -= 1
	tell(fighter, if quick.Left > 0 then quick else nil)
end

function Swagger.step(fighter: Fighter)
	local quick: Quick? = fighter.Memory.Quick
	if quick and Fighters.time(fighter) >= quick.Until then
		tell(fighter, nil)
	end
end

return Swagger
