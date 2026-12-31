--!strict
--[[
	I'll Bring It Back, for as long as it lasts: eight short lines on the floor round his feet, one for every way a king can go. They light up one
	after the other, as he looks into them. No sparks, no smoke.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local RunService = game:GetService("RunService")

local WAYS = 8
local FROM, SHORT, LONG = 2.2, 0.7, 3.2 -- studs: where they begin, and how far they go dark and lit
local ROUND_SECONDS = 1.6

local function aura(cue: ClientTypes.Cue)
	local body = cue.Body
	local ways = {}
	for i = 1, WAYS do
		ways[i] = Look.ribbon(if i % 2 == 0 then Look.Gold else Look.Ghost)
	end
	cue.Maid:Add(function()
		for _, way in ways do
			way.Give()
		end
	end)
	cue.Maid:Connect(RunService.RenderStepped, function()
		local covered = Doubles.isCovered(body)
		local feet = Look.onFloor(Hands.feet(body))
		local lit = Bodies.time(body) / ROUND_SECONDS * WAYS
		for i, way in ways do
			if covered then
				way.Place(feet, feet, 0)
				continue
			end
			local since = (lit - i) % WAYS -- how long ago it was looked into
			local long = SHORT + (LONG - SHORT) * math.exp(-since * 0.7) * math.min(1, since * 4)
			local turn = i / WAYS * math.pi * 2
			local out = Vector3.new(math.sin(turn), 0, math.cos(turn))
			way.Place(feet + out * FROM, feet + out * (FROM + long), 0.3)
		end
	end)
end

return { Aura = aura }
