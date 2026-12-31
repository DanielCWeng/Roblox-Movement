--!strict
--[[
	Kings: both of the kings he throws. King Toss flies straight, the awakened one follows the camera; where it stops, it goes
	off. With R during the wind-up of the toss he is behind them instead, and the king goes off in his hand. That is the
	Premove he has, so it has to come back afterwards.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Delayed = require("../../Fight/Delayed")
local FightTypes = require("../../Fight/FightTypes")
local Moves = require("../../Fight/Moves")

type Cast = FightTypes.Cast

local Kings = {}

function Kings.throw(cast: Cast)
	local params, moveId = cast.Params, cast.MoveId
	cast:Say(moveId)
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(1.2, 1.6, -2.4)),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		SteerDegreesPerSecond = params.SteerDegreesPerSecond,
		Hit = params.Touch,
		Look = `{moveId}Shot`,
		Touched = function(_, at)
			cast:Show(`{moveId}Burst`, { At = CFrame.new(at.Position) })
			Delayed.strike(cast, CFrame.new(at.Position), cast.Move.Hit :: any, 0)
		end,
	})
	cast:Recover()
end

function Kings.behind(cast: Cast)
	local premove = Characters.move("Hikaru", "Premove")
	Moves.cooldown(cast.Fighter, "Premove", premove.Cooldown or 0)
	cast:Startup()
	cast:Show("KingTossBurst", { At = cast:Here() * CFrame.new(0, 0, -3) })
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

return Kings
