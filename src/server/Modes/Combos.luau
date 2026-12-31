--!strict
--[[
	Combos: counts how often a player has landed the first combo of a character (Core/FirstCombo). The client teaches it for as
	long as the number is small: Screens/Coach.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local FirstCombo = require("@game/ReplicatedStorage/Shared/Core/FirstCombo")
local Profiles = require("./Profiles")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

type Fighter = FightTypes.Fighter

local TIMES = Config.Game.Coach.Times

local Combos = {
	Landed = Signal.new() :: Signal.Signal<Fighter, Fighter>, -- by whom, on whom
}

local routes: { [Fighter]: Route.Route } = setmetatable({}, { __mode = "k" }) :: any

-- How far this fighter is in it.
function Combos.of(fighter: Fighter): Route.Route
	local route = routes[fighter]
	if not route then
		route = Route.new(fighter.Character, FirstCombo.of(fighter.Character))
		routes[fighter] = route
	end
	return route
end

-- Every blow of the server comes by here.
function Combos.blow(blow: FightTypes.Blow)
	local fighter = blow.Attacker
	local player = fighter.Player
	if not player or blow.Victim == fighter then
		return
	end
	local route, now = Combos.of(fighter), os.clock()
	local was = route.Finished
	Route.wait(route, now)
	Route.blow(route, blow.MoveId, Route.through(blow.Outcome), now, blow.Damage, blow.Victim)
	if route.Finished and not was then
		local id = fighter.Character.Id
		Profiles.change(player, function(data)
			data.Combos[id] = math.min(TIMES, (data.Combos[id] or 0) + 1)
		end)
		Combos.Landed:Fire(fighter, blow.Victim)
	end
end

return Combos
