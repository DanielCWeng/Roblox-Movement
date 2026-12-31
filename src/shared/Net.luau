--!strict
--[[
	Net: every message between server and clients goes through here. One remote per channel, made by the server.

	Server:  Net.listen("Input", function(player, message) end)   Net.tell("Fight", { player }, message)
	Client:  Net.listen("Fight", function(message) end)           Net.ask("Input", message)

	Messages from clients are checked and limited here, before anybody's code sees them. What a handler still has to
	decide is whether this player may do this now. The messages are described in docs/v3/ARCHITECTURE.md, section 6.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Check = require("./Check")
local TokenBucket = require("./Core/TokenBucket")

export type Channel = {
	Unreliable: boolean?, -- may get lost or arrive out of order; must stay under 900 bytes
	FromClient: { PerSecond: number, Burst: number, Check: Check.Checker }?, -- nil: only the server talks here
}

-- AirJump is no button of its own: the player's client says so when a press of Jump has become the second jump.
local BUTTONS = {
	"M1",
	"Block",
	"Dash",
	"Skill1",
	"Skill2",
	"Skill3",
	"Skill4",
	"Special",
	"Awaken",
	"Escape",
	"Jump",
	"AirJump",
}

local CHANNELS: { [string]: Channel } = {
	-- What the player pressed. Buttons only; the server decides what it means.
	Input = {
		FromClient = {
			PerSecond = 45, -- a press and its release for each click, and nobody clicks with ten fingers. A lost release hurts
			Burst = 30,
			Check = Check.fields({
				Seq = Check.integer,
				Button = Check.oneOf(BUTTONS),
				Down = Check.boolean,
				At = Check.number(0, 1e7), -- workspace:GetServerTimeNow() modulo 1e6
				Look = Check.direction, -- camera direction
				Point = Check.vector, -- what the middle of the screen (or the soft target) points at
				Move = Check.optional(Check.vector), -- stick direction in the world, zero when standing
				Target = Check.optional(Check.integer), -- fighter id the client had in its sights
				Meant = Check.optional(Check.text(40)), -- the move that has begun on the player's screen
			}),
		},
	},
	-- Where the camera looks while a move or a dash can be steered, and whether the lock is on.
	Aim = {
		Unreliable = true,
		FromClient = {
			PerSecond = 20,
			Burst = 10,
			Check = Check.fields({ Look = Check.direction, Locked = Check.boolean }),
		},
	},
	Fight = {}, -- moves, hits, statuses, K.O.s: what everyone near must see
	Fx = { Unreliable = true }, -- decoration that may get lost
	Body = {}, -- to one player: pushes, corrections, slow motion, ragdoll
	Vitals = {}, -- to one player: cooldowns, clock, eval, refusals
	Scene = {}, -- cutscenes start and stop
	World = {}, -- things break and come back
	Mode = {}, -- menus, duels, scores, saved data the player may see
	Ask = { -- menus and dialogs ask for something by name; server/Modes checks the rest
		FromClient = {
			PerSecond = 4,
			Burst = 12,
			Check = Check.fields({
				Name = Check.text(32),
				Text = Check.optional(Check.text(64)),
				Number = Check.optional(Check.id),
				Flag = Check.optional(Check.boolean),
			}),
		},
	},
}

local Net = {}
Net.Buttons = BUTTONS

local isServer = RunService:IsServer()
local folder: Folder

if isServer then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name, channel in CHANNELS do
		local remote: Instance = Instance.new(if channel.Unreliable then "UnreliableRemoteEvent" else "RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

local function remoteOf(name: string): RemoteEvent
	assert(CHANNELS[name], `no channel called {name}`)
	return folder:WaitForChild(name) :: RemoteEvent
end

-- Has this message the shape that the channel asks for?
function Net.isFine(name: string, message: any): boolean
	local limits = CHANNELS[name].FromClient
	return limits ~= nil and limits.Check(message)
end

-- How many messages from this player were refused. Movement checks and the modes may read it; nobody is kicked for lag.
local refused: { [Player]: number } = {}
local buckets: { [Player]: { [string]: TokenBucket.Bucket } } = {}

local function accept(player: Player, name: string, limits, message: any): boolean
	local own = buckets[player]
	if not own then
		own = {}
		buckets[player] = own
	end
	local now = os.clock()
	local bucket = own[name] or TokenBucket.new(limits.Burst, now)
	own[name] = bucket
	if TokenBucket.take(bucket, now, limits.PerSecond, limits.Burst) and Net.isFine(name, message) then
		return true
	end
	refused[player] = (refused[player] or 0) + 1
	return false
end

function Net.refusedCount(player: Player): number
	return refused[player] or 0
end

-- Server handlers get (player, message); client handlers get (message).
function Net.listen(name: string, handler: (...any) -> ()): RBXScriptConnection
	local remote = remoteOf(name)
	if not isServer then
		return remote.OnClientEvent:Connect(handler)
	end
	local limits = CHANNELS[name].FromClient
	assert(limits, `clients never talk on {name}`)
	return remote.OnServerEvent:Connect(function(player, message, ...)
		if select("#", ...) == 0 and accept(player, name, limits, message) then
			handler(player, message)
		end
	end)
end

-- Server to some players. nil means everybody.
function Net.tell(name: string, players: { Player }?, message: any)
	local remote = remoteOf(name)
	if not players then
		remote:FireAllClients(message)
		return
	end
	for _, player in players do
		remote:FireClient(player, message)
	end
end

-- Client to the server.
function Net.ask(name: string, message: any)
	remoteOf(name):FireServer(message)
end

if isServer then
	Players.PlayerRemoving:Connect(function(player)
		buckets[player] = nil
		refused[player] = nil
	end)
end

return Net
