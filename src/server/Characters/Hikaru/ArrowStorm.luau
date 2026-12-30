--!strict
--[[
	ArrowStorm: Fifteen Arrows. The fan lies on the floor for everybody to read, then the arrows go off from left to right.
	One arrow is enough for anybody: the others pass them by. If he is hit before, the rest of them stay chalk.
]]

local ArrowFan = require("@game/ReplicatedStorage/Shared/Core/ArrowFan")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Hitbox = require("../../Fight/Hitbox")

local PEOPLE_FOR_A_TITLE = 3

return function(cast: FightTypes.Cast)
	local params, hit = cast.Params, cast.Move.Hit :: any
	local shape = { Kind = "Line", Length = params.Length, Width = params.Width, Height = params.Height }
	cast:Say("ArrowStorm")
	cast:Startup()
	local from = cast:Here()
	cast:Show("ArrowStormFan", { At = from })
	cast:Wait(params.WarnFrames)
	local met: { [any]: boolean }, landed = {}, 0
	for index = 1, params.Arrows do
		local at = from * CFrame.Angles(0, ArrowFan.turn(index, params.Arrows, params.Degrees), 0)
		for _, victim in Hitbox.find(cast.Fighter, shape :: any, at) do
			if not met[victim] then
				met[victim] = true
				if cast:Give(victim, hit) == "Hit" then
					landed += 1
				end
			end
		end
		for _, thing in Hitbox.things(cast.Fighter, shape :: any, at) do
			if not met[thing] then
				met[thing] = true
				thing.Struck(cast.Fighter, hit.Damage, thing.At.Position)
			end
		end
		cast:Wait(params.EveryFrames)
	end
	if landed >= PEOPLE_FOR_A_TITLE then
		Events.Deed:Fire(cast.Fighter, "ArrowArtist", 1)
	end
	cast:Recover()
end
