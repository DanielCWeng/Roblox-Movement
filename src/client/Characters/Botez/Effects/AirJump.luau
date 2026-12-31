--!strict
--[[
	Their second jump: the one who isn't out is suddenly underneath, gives a leg up, and falls away again. Where this screen has
	no figure of her (a mannequin, a phone that draws less) there are only her bars. Its sound is AirJump, played with it.
]]

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Sister = require("../Sister")

local UNDER = 5.2 -- studs from the foot down to hers
local HOLDS, GONE = 9, 24 -- frames
local FALLS = 7 -- studs, from when she has thrown until she is gone

local function hop(cue: ClientTypes.Cue)
	local color = Look.Of[Sister.other(cue.Body.Model)]
	local at = cue.At * CFrame.new(0, -UNDER, 0)
	Look.ring(cue.At.Position, 0.6, 2.8, 0.3, { High = 1.2, Count = 14, Color = color })
	Fx.star(cue.At.Position, 1.8, color)
	cue.Maid:Add(Company.lend(cue.Body, "GivesLegUp", GONE / 60, function(t)
		local u = math.max(0, (t * 60 - HOLDS) / (GONE - HOLDS))
		return at * CFrame.new(0, -FALLS * u * u, 0)
	end))
	cue:Wait(GONE)
	Look.column(at.Position - Vector3.new(0, FALLS, 0), color, 0.2)
end

return { AirJump = hop }
