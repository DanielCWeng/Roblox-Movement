--!strict
--[[
	Takeback: "wait, wait, wait". Undoes his own wind-up: the skill isn't used up, what it cost comes back, a punch steps the
	string back. Only before anything has been hit, and never his domain.
]]

local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hits = require("../../Fight/Hits")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("../../Fight/Moves")

type Fighter = FightTypes.Fighter

local Takeback = {}

function Takeback.canStart(fighter: Fighter): (boolean, string?)
	local running = fighter.Cast
	if
		not running
		or running.Move.Kind == "Domain"
		or running.Move.Kind == "Takeback"
		or next(running.Landed) ~= nil
		or running:Frame() > running.Move.Startup
	then
		return false, "NotNow"
	end
	return true, nil
end

function Takeback.run(cast: FightTypes.Cast)
	local fighter, undone = cast.Fighter, cast.Instead
	cast:Say("Takeback")
	if undone then
		cast:Show("TakebackUndo", { Move = undone.MoveId })
		if MoveClass.of(undone.MoveId) == "M1" then
			local chain, now = fighter.Chain, Fighters.time(fighter)
			ComboChain.takeBack(chain, chain.lastIndex, now, Config.Feel.M1 :: any, Config.Feel.FPS)
		else
			Moves.cooldown(fighter, undone.MoveId, 0)
		end
		if undone.Paid.Health > 0 then
			Hits.heal(fighter, undone.Paid.Health)
		end
	end
	cast:Startup()
	cast:Recover()
end

return Takeback
