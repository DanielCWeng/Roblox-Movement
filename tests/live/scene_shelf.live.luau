--[[
	What a scene needs all at once is made beforehand (Scenes/Shelf): the frame in which it begins makes little, whoever is
	quicker than that sees the same scene, and nothing is left behind.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")
local Stage = require("../../tools/viewer/lib/Stage")

local CFrame = roblox.CFrame
local MOST = 460 -- instances made in one frame. The copies of the people in the scene are three hundred of them
local ANSWERS = 1.5 -- seconds between a full bar and the press

return function(T: any)
	-- The most that one frame makes while somebody awakens (or opens the domain), and what lies in the scene in the middle of it.
	local function playing(id: string, waits: number, domain: boolean): (number, number, any)
		local stage = Stage.new({ ping = 0.05, set = { "Place.Empty=true" } })
		local cast, player = Cast.find(stage), stage:player()
		local client = player.client
		stage:advance(1)
		local own = cast:become(player, id, CFrame.new(0, 0, 0))
		cast:opponent(cast:feet(own), 6, "Dummy")
		stage:advance(1)
		if domain then
			cast:fillMeter(own)
			player:script("0.1 G")
			stage:advance(6.5)
		end
		cast:fillMeter(own)
		stage:advance(waits)
		local most, made = 0, client.nextId
		stage.tracer = function(machine)
			if machine == client then
				most = math.max(most, client.nextId - made)
				made = client.nextId
			end
		end
		player:script("0 G")
		stage:advance(if domain then 2 else 0.6)
		local parts = 0
		for _, item in client:service("Workspace").Scenes:GetDescendants() do
			parts += if item:IsA("BasePart") then 1 else 0
		end
		stage:advance(10)
		return most, parts, client
	end

	for _, case in { { "Polgar", false }, { "Gotham", true } } do
		local id: string, domain: boolean = case[1] :: any, case[2] :: any
		T.it(`{id}: {if domain then "the domain" else "awakening"} begins without a hitch`, function()
			local most, parts, client = playing(id, ANSWERS, domain)
			T.truthy(parts > 200, `only {parts} parts in the scene`)
			T.truthy(most <= MOST, `{most} instances in one frame`)
			T.eq(#client:service("Workspace").Scenes:GetChildren(), 0, "left behind")
			T.eq(client.errors, 0, "script errors")
			local _, without, other = playing(id, 0.05, domain)
			T.eq(without, parts, "the scene of somebody who presses at once")
			T.eq(other.errors, 0, "script errors")
		end)
	end
end
