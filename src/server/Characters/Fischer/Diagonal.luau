--!strict
--[[
	Diagonal: Long Diagonal and what becomes of it when the button is held: The Poisoned Pawn. He goes in after something that
	looks free. If nobody is there to be hit, the way back is shut, and he stands there until he has got his blade out.
	A block is somebody: only thin air locks him in.
]]

local FightTypes = require("../../Fight/FightTypes")
local Strike = require("../../Fight/Behaviours/Strike")

type Cast = FightTypes.Cast

local Diagonal = {}

function Diagonal.long(cast: Cast)
	cast:Wait(cast.Params.HeldAt)
	if cast:Holding() then
		cast:Become("PoisonedPawn")
	else
		Strike(cast)
	end
end

local function hasMet(cast: Cast): boolean
	for _, outcome in cast.Landed do
		if outcome ~= "Dodged" then
			return true
		end
	end
	return false
end

function Diagonal.deep(cast: Cast)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	if hasMet(cast) then
		cast:Recover()
	else
		cast:Say("LockedIn")
		cast:Become("LockedIn")
	end
end

function Diagonal.lockedIn(cast: Cast)
	cast:Recover()
end

return Diagonal
