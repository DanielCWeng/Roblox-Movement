--!strict
--[[
	Speakers: the Sound objects everything is played with, kept and lent out again. A file that doesn't load stays silent.
	Never more than Config.Art.Limits.Sounds at once. Then whatever matters least has to go: other people's noise before the
	own fight, and among equals the quietest old one.
]]

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")

type Speaker = { Part: Part, Sound: Sound, StartedAt: number, Rank: number, Loud: number, Serial: number }

export type Order = {
	Id: number,
	Volume: number,
	Pitch: number,
	Group: string,
	Range: number,
	At: (BasePart | Vector3)?,
	Rank: string?, -- how much it would be missed, see RANKS; default by group
}

local RANKS = {
	Around = 0, -- the town, other people's fights
	Usual = 1,
	Warning = 2, -- somebody close by begins a move
	Own = 3, -- what one does, and what is done to one
	Decisive = 4, -- a K.O.
}
local RANK_OF_GROUP: { [string]: string } = { World = "Around", Interface = "Own", Scene = "Own" }
local FADES = 0.5 -- a sound that has been going for a second is worth this much less
local FULL_WITHIN = 14 -- studs
local LONGEST = 12 -- seconds; no single sound of ours is longer
local HUSH_IN, HUSH_OUT = 0.04, 0.25

local Speakers = {}

local folder = Instance.new("Folder")
folder.Name = "Sounds"
folder.Parent = SoundService
local places = Instance.new("Folder")
places.Name = "Speakers"
places.Parent = workspace

local groups: { [string]: SoundGroup } = {}
local free: { Speaker } = {}
local busy: { Speaker } = {}
local hushed: { [string]: boolean } = {}

-- Scene is what a cutscene plays itself: it is heard while everything else is silent.
local VOLUME = { Fight = 1, Voice = 0.8, Music = 0.6, Interface = 0.8, World = 0.8, Scene = 1 }
local HUSHED = { Fight = true, World = true, Music = true, Voice = false, Interface = false, Scene = false }

local function groupVolume(name: string): number
	local quiet = (HUSHED :: any)[name] and next(hushed) ~= nil
	if quiet then
		return 0
	end
	local own = if name == "Music" then Settings.get("Music") elseif name == "Voice" then Settings.get("Voices") else 1
	return (VOLUME :: any)[name] * own * Settings.get("Volume")
end

local function refresh(seconds: number)
	for name, group in groups do
		local volume = groupVolume(name)
		if group.Volume ~= volume then
			TweenService:Create(group, TweenInfo.new(seconds), { Volume = volume }):Play()
		end
	end
end

-- For loops that aren't played by the pool: they obey the same volume and are hushed with the rest.
function Speakers.group(name: string): SoundGroup
	local known = groups[name]
	if known then
		return known
	end
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Volume = groupVolume(name)
	group.Parent = SoundService
	groups[name] = group
	return group
end

local function make(): Speaker
	local part = Instance.new("Part")
	part.Name = "Speaker"
	part.Size = Vector3.one * 0.2
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Parent = places
	local sound = Instance.new("Sound")
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = FULL_WITHIN
	return { Part = part, Sound = sound, StartedAt = 0, Rank = 0, Loud = 0, Serial = 0 }
end

local function stop(speaker: Speaker)
	local index = table.find(busy, speaker)
	if index then
		table.remove(busy, index)
		speaker.Serial += 1
		speaker.Sound:Stop()
		table.insert(free, speaker)
	end
end

-- Makes room for one of this rank. False: everything that sounds now would be missed more.
local function makeRoom(rank: number): boolean
	while #busy >= Config.Art.Limits.Sounds do
		local least, value = busy[1], math.huge
		for _, speaker in busy do
			local worth = speaker.Loud - (os.clock() - speaker.StartedAt) * FADES
			if speaker.Rank < least.Rank or (speaker.Rank == least.Rank and worth < value) then
				least, value = speaker, worth
			end
		end
		if least.Rank > rank then
			return false
		end
		stop(least)
	end
	return true
end

function Speakers.rank(name: string?, group: string): number
	return (RANKS :: any)[name or RANK_OF_GROUP[group] or "Usual"]
end

-- As loud as it is here.
local function loudness(order: Order, at: Vector3?): number
	local away = if at then (at - workspace.CurrentCamera.CFrame.Position).Magnitude else 0
	return order.Volume * FULL_WITHIN / math.max(away, FULL_WITHIN)
end

function Speakers.play(order: Order)
	local rank = Speakers.rank(order.Rank, order.Group)
	if not makeRoom(rank) then
		return
	end
	local at = order.At
	local place = if typeof(at) == "Instance" then (at :: BasePart).Position else at :: Vector3?
	local speaker = table.remove(free) or make()
	table.insert(busy, speaker)
	speaker.StartedAt = os.clock()
	speaker.Rank, speaker.Loud = rank, loudness(order, place)
	speaker.Serial += 1
	local serial = speaker.Serial
	local sound = speaker.Sound
	if place then
		speaker.Part.Position = place
		sound.Parent = speaker.Part
	else
		sound.Parent = folder
	end
	sound.SoundId = `rbxassetid://{order.Id}`
	sound.Volume = order.Volume
	sound.PlaybackSpeed = order.Pitch
	sound.RollOffMaxDistance = order.Range
	sound.SoundGroup = Speakers.group(order.Group)
	sound.TimePosition = 0
	sound:Play()
	task.delay(LONGEST / math.max(order.Pitch, 0.5), function()
		if speaker.Serial == serial then
			stop(speaker)
		end
	end)
	sound.Ended:Once(function()
		if speaker.Serial == serial then
			stop(speaker)
		end
	end)
end

function Speakers.cut(group: string)
	for i = #busy, 1, -1 do
		if busy[i].Sound.SoundGroup == groups[group] then
			stop(busy[i])
		end
	end
end

-- Silence for fight, town and music. Several may ask for it; the last one to take it back ends it.
function Speakers.hush(reason: string, on: boolean)
	if on then
		hushed[reason] = true
	else
		hushed[reason] = nil
	end
	refresh(if on then HUSH_IN else HUSH_OUT)
end

function Speakers.count(): number
	return #busy
end

for _, id in { "Volume", "Music", "Voices" } do
	Settings.watch(id, function()
		refresh(0.1)
	end)
end

return Speakers
