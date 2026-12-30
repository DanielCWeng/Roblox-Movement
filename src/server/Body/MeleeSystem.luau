--!strict
--[[
	MeleeSystem: connects everything in Body/ to the game: the two moves everybody shares, the buttons, the bodies of dummies,
	and the rule that fighters don't bump into each other. Owner: CORE_FEEL.
]]

local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")

local Dashes = require("./Dashes")
local Escapes = require("./Escapes")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FrontDash = require("./Moves/FrontDash")
local InputIntake = require("./InputIntake")
local LateDefence = require("./LateDefence")
local M1 = require("./Moves/M1")
local Moves = require("../Fight/Moves")
local Puppets = require("./Puppets")

type Fighter = FightTypes.Fighter

local GROUP = "Fighters"

-- Two bodies pushing each other over a network only shake. They pass, and drift apart by themselves (Core/RoomAhead).
local function dontCollide(fighter: Fighter)
	for _, part in fighter.Model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = GROUP
		end
	end
end

return {
	Needs = { "FightSystem" },
	init = function()
		PhysicsService:RegisterCollisionGroup(GROUP)
		PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
		Moves.register("M1", M1)
		Moves.register("FrontDash", FrontDash)

		Events.FighterSpawned:Connect(function(fighter)
			dontCollide(fighter)
			if not fighter.Player then
				Puppets.add(fighter)
			end
		end)
		Events.FighterRemoved:Connect(Puppets.remove)
		Events.HitLanded:Connect(function(blow)
			if blow.Outcome == "Hit" then
				Escapes.noteHit(blow.Victim, blow.Attacker)
			end
			if blow.Outcome ~= "Dodged" and blow.Outcome ~= "Armoured" then
				Dashes.caught(blow.Victim)
			end
		end)
	end,
	start = function()
		InputIntake.listen()
		LateDefence.listen()
		RunService.PreSimulation:Connect(Puppets.step)
	end,
}
