--!strict
--[[
	Speakers: the Sound objects everything is played with, kept and lent out again.
	Never more than Config.Art.Limits.Sounds at once: then the quietest old one stops. A file that doesn't load stays silent.
]]

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")

type Speaker = { Part: Part, Sound: Sound, StartedAt: number, Loud: number, Serial: number }

export type Order = {
	Id: number,
	Volume: number,
	Pitch: number,
	Group: string,
	Range: number,
	At: (BasePart | Vector3)?,
}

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
	sound.RollOffMinDistance = 14
	return { Part = part, Sound = sound, StartedAt = 0, Loud = 0, Serial = 0 }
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

-- The one that is missed least: quiet and old.
local function makeRoom()
	while #busy >= Config.Art.Limits.Sounds do
		local least, value = busy[1], math.huge
		for _, speaker in busy do
			local worth = speaker.Loud - (os.clock() - speaker.StartedAt) * 0.5
			if worth < value then
				least, value = speaker, worth
			end
		end
		stop(least)
	end
end

function Speakers.play(order: Order)
	makeRoom()
	local speaker = table.remove(free) or make()
	table.insert(busy, speaker)
	speaker.StartedAt = os.clock()
	speaker.Loud = order.Volume
	speaker.Serial += 1
	local serial = speaker.Serial
	local at = order.At
	local sound = speaker.Sound
	if at then
		speaker.Part.Position = if typeof(at) == "Vector3" then at else (at :: BasePart).Position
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
