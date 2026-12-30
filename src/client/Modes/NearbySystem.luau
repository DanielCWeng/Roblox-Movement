--!strict
--[[
	NearbySystem: whom one could ask for a duel right here, and whose emote one could join. Owner: MODES. A tap on "Interact"
	joins, holding it asks. The interface draws the hint from ClientState.State.Nearby. The server checks everything again.
]]

local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local ClientState = require("./ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Input = require("../Control/Input")
local Movement = require("../Control/Movement")

type Body = ClientTypes.Body
type Near = { Duel: number?, Join: number? }

local DUEL, EMOTES = Config.Game.Duel, Config.Game.Emotes
local LOOK_SECONDS = 0.1

local prompts = 0 -- cards of the map that answer to the same key
local press = 0 -- counts presses, so that a hold knows whether it is still the same one

local function hasRoom(body: Body): boolean
	local value = body.Model:GetAttribute("Emote")
	if type(value) ~= "string" then
		return false
	end
	local id, count, place = string.match(value, "^(%w+)/(%d+)/(%d+)$")
	local rule = id and EMOTES.Joinable[id]
	return rule ~= nil and place == "1" and (tonumber(count) :: number) <= rule.Others
end

local function isInTown(userId: number): boolean
	for _, row in ClientState.State.Players do
		if row.UserId == userId then
			return row.Place == "Town"
		end
	end
	return false
end

local function find(): Near
	local state, mine = ClientState.State, Bodies.mine()
	if
		not mine
		or state.Phase ~= "Playing"
		or state.Duel
		or prompts > 0
		or Movement.Halted
		or state.FreeAt > workspace:GetServerTimeNow()
	then
		return {}
	end
	local near: Near = {}
	local duelAt, joinAt = DUEL.RequestRange, EMOTES.JoinRange
	for _, body in Bodies.all() do
		local player = body.Player
		if not player or body == mine then
			continue
		end
		local studs = (body.Root.Position - mine.Root.Position).Magnitude
		if studs <= joinAt and hasRoom(body) then
			near.Join, joinAt = body.Id, studs
		end
		if studs <= duelAt and not state.Training.InBay and isInTown(player.UserId) then
			near.Duel, duelAt = player.UserId, studs
		end
	end
	return near
end

local function look()
	local before, now = ClientState.State.Nearby, find()
	if before.Duel ~= now.Duel or before.Join ~= now.Join then
		ClientState.set("Nearby", now)
	end
end

local function interact(isDown: boolean)
	press += 1
	if not isDown then
		return
	end
	local mine, near = press, ClientState.State.Nearby
	if near.Duel then
		task.wait(DUEL.RequestHeldSeconds)
	end
	if near.Duel and press == mine then
		ClientState.ask("Duel", near.Duel)
	elseif near.Join and ClientState.State.Nearby.Join == near.Join then
		ClientState.ask("JoinEmote", near.Join)
	end
end

return {
	Needs = { "BodiesSystem", "ModesSystem", "ControlSystem" },
	start = function()
		Input.on("Interact", interact)
		ProximityPromptService.PromptShown:Connect(function()
			prompts += 1
		end)
		ProximityPromptService.PromptHidden:Connect(function()
			prompts = math.max(0, prompts - 1)
		end)
		local since = 0
		RunService.Heartbeat:Connect(function(dt)
			since += dt
			if since >= LOOK_SECONDS then
				since = 0
				look()
			end
		end)
	end,
}
