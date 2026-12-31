--!strict
--[[
	BackRank: the Rook flies out on its chain. Whoever it meets first is pulled in along the line, and arrives in front of his
	shoe. Everything is one way: they slide for exactly as long as he needs to lift his foot.
]]

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Push = require("../../Body/Push")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Cast = FightTypes.Cast

local FLAT = Vector3.new(1, 0, 1)

return function(cast: Cast)
	local params = cast.Params
	local hits = cast.Move.Hits :: { Types.Hit }
	cast:Startup()
	local caught = cast:Strike(hits[1])[1]
	if not caught then
		cast:Wait(params.MissRecovery)
		cast:Finish()
		return
	end
	Events.Deed:Fire(cast.Fighter, "OpenFile", 1)
	local way = (cast:Here().Position - caught.Root.Position) * FLAT
	if way.Magnitude > params.Near then
		Push.slide(caught, way.Unit, way.Magnitude - params.Near, params.PullFrames)
	end
	cast:Wait(hits[2].At :: number)
	if Fighters.get(caught.Id) == caught then
		cast:Give(caught, hits[2])
	end
	cast:Recover()
end
