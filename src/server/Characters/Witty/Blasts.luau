--!strict
--[[
	Blasts: a place where something of his is about to go off. It goes off on his own time even if he has been knocked down
	meanwhile, and it can be put off while he is still riding there.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Place = require("../../World/Place")
local Summons = require("./Summons")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

export type Blast = {
	Cast: Cast,
	MoveId: string,
	Arena: string,
	At: Vector3, -- on the floor
	Hit: Types.Hit,
	Due: number, -- his own time
}

local MIDDLE = Vector3.new(0, 2, 0)

local Blasts = {}

local function list(fighter: Fighter): { Blast }
	fighter.Memory.Blasts = fighter.Memory.Blasts or {}
	return fighter.Memory.Blasts
end

function Blasts.now(cast: Cast, at: Vector3, hit: Types.Hit, moveId: string?)
	local fighter, middle = cast.Fighter, CFrame.new(at + MIDDLE)
	local shape = hit.Shape :: any
	for _, victim in Hitbox.find(fighter, shape, middle, true) do
		Summons.deal(cast, victim, hit, at, moveId)
	end
	for _, thing in Hitbox.things(fighter, shape, middle) do
		thing.Struck(fighter, hit.Damage, at)
	end
	Place.breakAt(middle.Position, shape.Radius, if fighter.Model:GetAttribute("Awake") then 2 else 1, fighter)
end

function Blasts.after(cast: Cast, at: Vector3, hit: Types.Hit, frames: number): Blast
	local blast: Blast = {
		Cast = cast,
		MoveId = cast.MoveId,
		Arena = cast.Fighter.Arena,
		At = at,
		Hit = hit,
		Due = Fighters.time(cast.Fighter) + frames / 60,
	}
	table.insert(list(cast.Fighter), blast)
	return blast
end

function Blasts.step(fighter: Fighter)
	local waiting = list(fighter)
	for i = #waiting, 1, -1 do
		local blast = waiting[i]
		if Fighters.time(fighter) >= blast.Due then
			table.remove(waiting, i)
			if blast.Arena == fighter.Arena then
				Blasts.now(blast.Cast, blast.At, blast.Hit, blast.MoveId)
			end
		end
	end
end

return Blasts
