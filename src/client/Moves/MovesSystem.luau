--!strict
--[[
	MovesSystem: passes what the server says about fights on to the modules that show it, and steps them once a frame.
]]

local RunService = game:GetService("RunService")

local AirJumps = require("./AirJumps")
local Bearing = require("./Bearing")
local Blows = require("./Blows")
local Bodies = require("../Bodies")
local Casts = require("./Casts")
local ClientTypes = require("../ClientTypes")
local Cues = require("./Cues")
local Doubles = require("../Scenes/Doubles")
local Events = require("../Events")
local Flights = require("./Flights")
local HitboxView = require("./HitboxView")
local Knockouts = require("./Knockouts")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Predict = require("../Control/Predict")
local Sounds = require("../Sound/Sounds")

type Body = ClientTypes.Body

local function target(message: any): Body?
	return if message.Target then Bodies.get(message.Target) else nil
end

local function start(body: Body, message: any)
	local predicted = message.Seq and Casts.get(-message.Seq)
	if predicted and predicted.Began == message.Move then
		Casts.rename(-message.Seq, message.Cast)
		Blows.rename(-message.Seq, message.Cast)
	else
		Casts.begin(body, message.Cast, message.Move, message.Startup, target(message))
	end
end

local function show(body: Body, message: any)
	if Doubles.isCovered(body) then
		return -- a scene is showing what it does
	end
	local playing = Casts.get(message.Cast)
	local data = message.Data or {}
	Cues.run({
		Body = body,
		Name = message.Cue,
		At = if typeof(data.At) == "CFrame" then data.At else body.Root.CFrame,
		Mine = body.IsLocal,
		Maid = if playing then playing.Maid else nil,
		Victim = if data.Victim then Bodies.get(data.Victim) else nil,
		CastId = message.Cast,
		Move = if playing then playing.Move else nil,
		Data = data,
	})
end

local function say(body: Body, message: any)
	local character = body.Character
	local other = string.match(message.Line, "^Meets/(.+)$")
	local text: any = if other then character.Meets and character.Meets[other] else character.Lines[message.Line]
	if text then
		local words = Names.text(text)
		Sounds.voice(body, words)
		Events.Said:Fire(body, words)
	end
end

-- Messages about one body, by Kind.
local onFight: { [string]: (Body, any) -> () } = {
	Start = start,
	Turn = function(_, message)
		local playing = Casts.get(message.Cast)
		if playing and playing.Guessed == message.Move then
			playing.Guessed = nil -- the own hand was quicker
			return
		end
		Casts.turn(message.Cast, message.Move, target(message))
	end,
	End = function(_, message)
		Casts.finish(message.Cast, message.Reason)
	end,
	Show = show,
	Say = say,
	Dash = function(body, message)
		if not body.IsLocal then -- the own one was shown at the press
			Bearing.dash(body, message.Dash, message.Direction)
		end
	end,
	AirJump = function(body, message)
		if not body.IsLocal then
			AirJumps.begin(body, message.Direction)
		end
	end,
	Ragdoll = function(body, message)
		Bearing.fall(body, message.On, message.Frames)
	end,
	Status = function(body, message)
		Bearing.status(body, message.Id, message.Seconds, message.Info)
	end,
	Awaken = function(body, message)
		Bearing.awaken(body, message.On)
	end,
	Shot = Flights.shoot,
	Minion = Flights.summon,
	Grab = function(owner, message)
		local victim = Bodies.get(message.Victim)
		if victim then
			Bearing.held(victim, owner, message.Pose, message.On)
		end
	end,
}

-- And those that aren't about one.
local onAny: { [string]: (any) -> () } = {
	Hit = Blows.seen,
	ShotTurn = Flights.turnShot,
	ShotEnd = Flights.endShot,
	MinionSay = Flights.sayMinion,
	MinionEnd = Flights.endMinion,
	Knockout = Knockouts.seen,
}

local function heard(message: any)
	local any = onAny[message.Kind]
	if any then
		any(message)
		return
	end
	local handler = onFight[message.Kind]
	local body = handler and Bodies.get(message.Fighter)
	if handler and body then
		handler(body, message)
	end
end

local function forget(body: Body)
	Casts.forget(body)
	Bearing.forget(body)
	AirJumps.forget(body)
	Flights.forget(body)
end

local function predict()
	Predict.Start = function(moveId, castId)
		local own = Bodies.mine()
		if own then
			Casts.begin(own, castId, moveId)
		end
	end
	Predict.Undo = function(castId)
		Casts.finish(castId, "Refused")
	end
	Predict.Turn = function(castId, moveId, victim)
		Casts.turn(castId, moveId, victim)
		local playing = Casts.get(castId)
		if playing then
			playing.Guessed = moveId
		end
	end
	Predict.Leave = function(castId)
		Casts.finish(castId, "Left")
	end
	Predict.Dash = function(kind, direction)
		local own = Bodies.mine()
		if own then
			Bearing.dash(own, kind, direction)
		end
	end
	Predict.AirJump = function(direction)
		local own = Bodies.mine()
		if own then
			AirJumps.begin(own, direction)
		end
	end
	Predict.Expected = Blows.expected
end

return {
	Needs = { "ControlSystem", "AnimatorSystem" },
	init = function()
		predict()
		Net.listen("Fight", heard)
		Net.listen("Fx", function(message: any)
			if message.Kind == "Minions" then
				Flights.moveMinions(message)
			end
		end)
		Events.BodyRemoved:Connect(forget)
		Events.BodyAdded:Connect(function(body)
			if body.Model:GetAttribute("Awake") then
				Bearing.awaken(body, true)
			end
		end)
	end,
	start = function()
		RunService.PreSimulation:Connect(function(dt)
			Cues.step()
			Casts.step()
			Bearing.step(dt)
			AirJumps.step()
			Flights.step(dt)
			HitboxView.step()
		end)
	end,
}
