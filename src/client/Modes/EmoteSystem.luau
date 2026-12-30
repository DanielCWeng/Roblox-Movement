--!strict
--[[
	EmoteSystem: shows who is doing which emote. Owner: MODES. The server writes it on the body: Emote = "<id>/<count>/<place>",
	place 1 for whoever began it. A character's own emote comes before a shared one of the same id. One's own ends
	here, in the frame in which one wants to walk, without waiting for the server.
]]

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local Facing = require("../Control/Facing")
local Joined = require("./SharedEmotesJoined")
local MovePlayer = require("../Moves/MovePlayer")
local Movement = require("../Control/Movement")
local Own = require("../Control/Own")
local SharedEmotes = require("./SharedEmotes")

type Body = ClientTypes.Body

local TOGETHER = 7 -- studs: whoever does the same emote as second within this distance is with the first
local FACING = "Emote"

local stops: { [Body]: () -> () } = {}

local function read(body: Body): (string?, number)
	local value = body.Model:GetAttribute("Emote")
	if type(value) ~= "string" then
		return nil, 0
	end
	local id, place = string.match(value, "^(%w+)/%d+/(%d+)$")
	return id, tonumber(place) or 0
end

local function stop(body: Body)
	local ends = stops[body]
	if ends then
		stops[body] = nil
		if body.IsLocal then
			Facing.pop(FACING)
		end
		ends()
	end
end

local function isMet(body: Body, id: string): boolean
	for _, other in Bodies.all() do
		if other ~= body and (other.Root.Position - body.Root.Position).Magnitude <= TOGETHER then
			local same, place = read(other)
			if same == id and place > 1 then
				return true
			end
		end
	end
	return false
end

local function begin(body: Body, id: string, place: number): (() -> ())?
	if id == "Win" then
		return MovePlayer.emote(body, id) or MovePlayer.emote(body, id, { Pose = "Win" })
	elseif place > 1 then
		return MovePlayer.emote(body, id, Joined.Others[id] or SharedEmotes[id])
	elseif Joined.First[id] and isMet(body, id) then
		return MovePlayer.emote(body, id, Joined.First[id])
	end
	return MovePlayer.emote(body, id) or MovePlayer.emote(body, id, SharedEmotes[id])
end

local function changed(body: Body)
	stop(body)
	local id, place = read(body)
	local ends = id and begin(body, id, place)
	if ends then
		stops[body] = ends
		if body.IsLocal then
			Facing.push(FACING, "Free") -- look at oneself from all sides
		end
	end
end

local function added(body: Body)
	body.Maid:Connect(body.Model:GetAttributeChangedSignal("Emote"), function()
		changed(body)
	end)
	body.Maid:Add(function()
		stop(body)
	end)
	changed(body)
end

return {
	Needs = { "BodiesSystem", "MovesSystem" },
	start = function()
		Events.BodyAdded:Connect(added)
		for _, body in Bodies.all() do
			added(body)
		end
		RunService.RenderStepped:Connect(function()
			local mine = Bodies.mine()
			if
				mine
				and stops[mine]
				and (Own.Cast or Own.Dash or Own.Blocking or Movement.stick().Magnitude > 0.1 or Movement.isAirborne())
			then
				stop(mine)
			end
		end)
	end,
}
