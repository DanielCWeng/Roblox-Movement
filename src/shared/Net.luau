--[[
	Net: the game's remotes. The server creates them; clients wait for them.

	Action  (client -> server): a player's combat input.
	Combat  (server -> clients): every combat event (move started, hit, i-frames, cutscene, ...).
	Dummy   (client -> server): training dummy menu and debug tools.
	Clock   (server -> clients): combat clock snapshots (slow motion).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local NAMES = { "Action", "Combat", "Dummy", "Clock" }
local FOLDER = "Remotes"

local cache: { [string]: RemoteEvent } = {}

local function folder(): Instance
	if RunService:IsServer() then
		local f = ReplicatedStorage:FindFirstChild(FOLDER)
		if not f then
			f = Instance.new("Folder")
			f.Name = FOLDER
			f.Parent = ReplicatedStorage
		end
		return f
	end
	return ReplicatedStorage:WaitForChild(FOLDER)
end

function Net.get(name: string): RemoteEvent
	local cached = cache[name]
	if cached then
		return cached
	end
	local f = folder()
	local remote: RemoteEvent
	if RunService:IsServer() then
		local existing = f:FindFirstChild(name)
		if existing then
			remote = existing :: RemoteEvent
		else
			remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = f
		end
	else
		remote = f:WaitForChild(name) :: RemoteEvent
	end
	cache[name] = remote
	return remote
end

function Net.init()
	for _, n in NAMES do
		Net.get(n)
	end
end

return Net
