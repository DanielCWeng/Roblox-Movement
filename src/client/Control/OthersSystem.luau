--!strict
--[[
	OthersSystem: draws what the server has ordered other bodies to do, at once and smoothly: dashes, steps of moves,
	knockback, falls, hitstop shake. Owner: CORE_FEEL. The drawing itself is Control/Overlay.
]]

local Bodies = require("../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Clocks = require("./Clocks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Overlay = require("./Overlay")
local Paths = require("@game/ReplicatedStorage/Shared/Core/Paths")
local RoomAhead = require("@game/ReplicatedStorage/Shared/Core/RoomAhead")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Body = ClientTypes.Body

local Feel = Config.Feel
local FPS = Feel.FPS
local KICK = 14 -- studs per second a blow throws the upper body

local function roomFor(body: Body): (Vector3, number) -> number
	return function(direction, gap)
		local here = Overlay.position(body)
		local others = {}
		for _, other in Bodies.all() do
			if other ~= body and other.Model:GetAttribute("Downed") ~= true then
				local way = Overlay.position(other) - here
				if math.abs(way.Y) < 5 then
					table.insert(others, { X = way.X, Z = way.Z })
				end
			end
		end
		return RoomAhead.studs(direction.X, direction.Z, others, gap)
	end
end

local function fly(body: Body, path: Paths.Path?, direction: Vector3)
	if path and not body.IsLocal then
		Overlay.fly(body, path, direction, roomFor(body))
	end
end

local function push(body: Body, order: any)
	if order.Kind == "Stop" then
		Overlay.land(body)
	elseif order.Kind == "Slide" then
		fly(body, Paths.slide(order.Studs, order.Frames), order.Direction)
	elseif order.Kind == "Launch" then
		local launch: Types.Launch = order.Launch
		fly(body, Paths.throw(launch, workspace.Gravity), order.Direction)
		local up = if launch.Height < 0 then -1.5 else 0.35
		Overlay.kick(body, (order.Direction + Vector3.new(0, up, 0)) * KICK)
	end
end

local function dash(body: Body, message: any)
	local numbers = (Feel.Dash :: any)[message.Dash]
	fly(body, Paths.dash(message.Dash, numbers, 0, 0), message.Direction)
end

-- The steps and leaps inside other people's moves. They start when their frame comes on that body's own time.
local casting: { [Body]: number } = setmetatable({}, { __mode = "k" }) :: any

local function moves(body: Body, message: any)
	local ok, move: any = pcall(Characters.move, body.Character.Id, message.Move)
	if not ok or not move.Motion or body.IsLocal then
		return
	end
	casting[body] = message.Cast
	local startedAt = Clocks.time(body.Id)
	for _, motion in move.Motion :: { any } do
		if motion.Kind == "Leap" or motion.Kind == "Rush" then
			task.spawn(function()
				while casting[body] == message.Cast and Clocks.time(body.Id) - startedAt < (motion.At - 1) / FPS do
					task.wait()
				end
				if casting[body] == message.Cast then
					fly(body, Paths.of(motion), message.Look)
				end
			end)
		end
	end
end

local function moveOver(body: Body, message: any)
	if casting[body] == message.Cast then
		casting[body] = nil
		if message.Reason ~= "Done" then
			Overlay.land(body)
		end
	end
end

local function fall(body: Body, message: any)
	if message.On then
		Overlay.goLimp(body)
	else
		Overlay.getUp(body, math.max(message.Frames, 8) / FPS)
	end
end

local function hit(message: any)
	local victim = Bodies.get(message.Victim)
	if victim and message.Stop > 0 and message.Outcome ~= "Dodged" then
		local flat = Vector3.new(message.Direction.X, 0, message.Direction.Z)
		if flat.Magnitude > 0.01 then
			Overlay.shake(victim, flat.Unit, message.Stop / FPS)
		end
	end
end

local onFight: { [string]: (Body, any) -> () } = {
	Push = function(body, message)
		push(body, message.Push)
	end,
	Dash = dash,
	Ragdoll = fall,
	Start = moves,
	End = moveOver,
}

return {
	Needs = { "ControlSystem" },
	init = function()
		Net.listen("Fight", function(message: any)
			if message.Kind == "Hit" then
				hit(message)
				return
			end
			local handler = onFight[message.Kind]
			local body = handler and Bodies.get(message.Fighter)
			if handler and body then
				handler(body, message)
			end
		end)
		Events.BodyAdded:Connect(function(body)
			if body.Model:GetAttribute("Downed") then
				Overlay.goLimp(body)
			end
		end)
		Events.BodyRemoved:Connect(function(body)
			casting[body] = nil
			Overlay.forget(body)
			Clocks.forget(body.Id)
		end)
	end,
}
