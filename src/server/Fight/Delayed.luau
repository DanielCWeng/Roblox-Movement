--!strict
--[[
	Delayed: hits that arrive after their cast may already be over: something falls from the sky, a trap closes.
	Owner: CORE_KIT. They wait on the time of whoever sent them, and are lost with them.
]]

local Blows = require("../World/Blows")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Hitbox = require("./Hitbox")
local Hits = require("./Hits")
local Shapes = require("@game/ReplicatedStorage/Shared/Core/Shapes")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter
type Waiting = {
	Cast: FightTypes.Cast,
	Move: Types.Move,
	MoveId: string,
	Arena: string,
	Due: number,
	Run: (Waiting) -> (),
}

local Delayed = {}

local all: { Waiting } = {}

-- Strikes everybody in the shape of `hit`, placed at `at`, after so many frames. done: whom it really hit.
function Delayed.strike(cast: FightTypes.Cast, at: CFrame, hit: Types.Hit, frames: number, done: (({ Fighter }) -> ())?)
	local fighter = cast.Fighter
	local shape = hit.Shape
	assert(shape, `the delayed hit of {cast.MoveId} has no shape`)
	table.insert(all, {
		Cast = cast,
		Move = cast.Move,
		MoveId = cast.MoveId,
		Arena = fighter.Arena,
		Due = Fighters.time(fighter) + frames / 60,
		Run = function(waiting)
			local struck = {}
			for _, victim in Hitbox.find(fighter, shape, at, true) do
				local outcome = Hits.deal(fighter, victim, hit, {
					MoveId = waiting.MoveId,
					Cast = cast,
					From = at.Position,
					Family = waiting.Move.Family,
				})
				cast.Landed[victim] = outcome
				if outcome == "Hit" or outcome == "GuardBreak" then
					table.insert(struck, victim)
				end
			end
			Blows.breakAt(at.Position, Shapes.reach(shape), Blows.powerOf(fighter, hit), fighter)
			if done then
				done(struck)
			end
		end,
	})
end

-- Every tick, by FightSystem.
function Delayed.step()
	for i = #all, 1, -1 do
		local waiting = all[i]
		local fighter = waiting.Cast.Fighter
		if fighter.State.dead or Fighters.get(fighter.Id) ~= fighter or fighter.Arena ~= waiting.Arena then
			table.remove(all, i)
		elseif Fighters.time(fighter) >= waiting.Due then
			table.remove(all, i)
			waiting.Run(waiting)
		end
	end
end

return Delayed
