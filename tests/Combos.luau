--[[
	Combos: walks through the routes of shared/Combos frame by frame, for the specs and scripts/kit_tables.
]]

local ComboWalk = require("../src/shared/Core/ComboWalk")
local Config = require("../src/shared/Config")
local MoveClass = require("../src/shared/Core/MoveClass")
local Roster = require("./Roster")
local Routes = require("../src/shared/Core/Routes")
local Written = require("../src/shared/Combos")

local Combos = {}

type Route = Written.Route

Combos.Routes = {} :: { [string]: { Route } }
for id in Written do
	Combos.Routes[id] = Routes.of(Roster.All[id])
end

-- Walks the route. Returns the damage and the tightest gap in frames; below 0 it isn't a combo.
function Combos.walk(id: string, route: Route): (number, number)
	local character = Roster.All[id]
	local damage = 0
	for _, step in route.Steps do
		damage += Roster.damage(ComboWalk.move(character, step))
	end
	return damage, ComboWalk.spare(character, route.Steps, route.Travel)
end

-- The first punch of a route that can't be the one it says, counted as Core/ComboChain does. nil: all of them can.
function Combos.miscount(id: string, route: Route): string?
	local character = Roster.All[id]
	local next = 1
	for i, step in route.Steps do
		local punch = tonumber(string.match(step, "^P(%d)$"))
		if punch then
			if punch ~= next then
				return `step {i} says {step}`
			end
			next = punch % 4 + 1
		else
			local move = character.Moves[step]
			if MoveClass.startsAfresh(step, move) then
				next = move.Params and move.Params.SetsStringTo or 1
			end
		end
	end
	return nil
end

function Combos.names(id: string, route: Route): string
	local list = {}
	for _, step in route.Steps do
		local text: any = if string.match(step, "^P%d$") then "M1" else Roster.All[id].Moves[step].Name
		table.insert(list, if type(text) == "string" then text else text.Parody)
	end
	return table.concat(list, " > ")
end

Combos.Cap = Config.Fight.Combo.DamageCap

return Combos
