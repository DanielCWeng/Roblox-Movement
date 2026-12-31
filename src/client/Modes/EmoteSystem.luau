--!strict
--[[
	EmoteSystem: shows who is doing which emote. The server writes it on the body: Emote = "<id>/<serial>/<place>/<room>",
	place 1 for whoever began it. A character's own emote comes before a shared one of the same id. One's own ends
	here, in the frame in which one wants to walk, without waiting for the server.
]]

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local Characters = require("../Characters")
local ClientState = require("./ClientState")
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
	local id, place = string.match(value, "^(%w+)/%d+/(%d+)/")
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
	elseif id == "Lose" then
		return MovePlayer.emote(body, id) or MovePlayer.emote(body, id, SharedEmotes.Resign)
	elseif place > 1 then
		return MovePlayer.emote(body, id, Joined.Others[id] or SharedEmotes[id])
	elseif Joined.First[id] and isMet(body, id) then
		return MovePlayer.emote(body, id, Joined.First[id])
	end
	return MovePlayer.emote(body, id) or MovePlayer.emote(body, id, SharedEmotes[id])
end

local function facesCamera(body: Body, id: string?): boolean
	local own: ClientTypes.Emotes? = Characters.part(body.Character.Id, "Emotes")
	local emote = id and own and own[id]
	return emote ~= nil and emote.FacesCamera == true
end

local function changed(body: Body)
	stop(body)
	local id, place = read(body)
	local ends = id and begin(body, id, place)
	if ends then
		stops[body] = ends
		if body.IsLocal then
			-- Look at oneself from all sides.
			Facing.push(FACING, "Free", nil, if facesCamera(body, id) then -Camera.look() else nil)
			if id == "Lose" then
				Camera.turn(-body.Root.CFrame.LookVector) -- whoever has won is on that side, too
			end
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

local function stopMine()
	local mine = Bodies.mine()
	if mine then
		stop(mine)
	end
end

-- Before a duel nobody can walk, and whoever pushes the stick already still bows.
local function isHeld(): boolean
	local duel = ClientState.State.Duel
	return duel ~= nil and duel.Stage == "Countdown"
end

return {
	Needs = { "BodiesSystem", "MovesSystem", "ModesSystem" },
	start = function()
		Events.BodyAdded:Connect(added)
		for _, body in Bodies.all() do
			added(body)
		end
		Movement.Jumped:Connect(stopMine)
		RunService.RenderStepped:Connect(function()
			local isWalking = Movement.stick().Magnitude > 0.1 and not isHeld()
			if Own.Cast or Own.Dash or Own.Blocking or isWalking then
				stopMine()
			end
		end)
	end,
}
