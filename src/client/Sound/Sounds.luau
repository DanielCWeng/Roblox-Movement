--!strict
--[[
	Sounds: plays sounds by name. Names come from Library and from each character's Sounds module.
	Layers, a little random pitch, never the same file twice in a row, volume groups, pooling. A sound that fails to load is
	silent and never an error.

	A character's Sounds module may also hold: Voice = { Ids, Pitch, Spread } for the knocks under the subtitles,
	Awakening = a song for the Sequencer.
]]

local RunService = game:GetService("RunService")

local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Library = require("./Library")
local Sequencer = require("./Sequencer")
local Settings = require("../Modes/Settings")
local Songs = require("./Songs")
local Speakers = require("./Speakers")

-- Rank: how much it would be missed when too much sounds at once, see Speakers.
export type Options = {
	Volume: number?,
	Pitch: number?,
	Group: string?,
	Delay: number?,
	Character: string?,
	Rank: string?,
}

type Music = { Name: string, Priority: number, Player: Sequencer.Player }
type Voice = { Ids: { number }, Pitch: number, Spread: number }

local RANGE = 90
local SPREAD = 0.06 -- random pitch, up and down
local ECHO = 0.035 -- the same sound twice within this many seconds is one
local KNOCK_SECONDS = 0.085
local MOST_KNOCKS = 16
local AWAKENING_RANGE = 90
local VOICE: Voice = { Ids = { 9126267420 }, Pitch = 1.5, Spread = 0.2 }

local Sounds = {}

local random = Random.new()
local lastOf: { [any]: number } = {} -- layer -> index played last
local lastAt: { [string]: { When: number, Rank: number } } = {}
local music: { [string]: Music } = {}
local OVER_AWAKENED = 10 -- priority

local awakened: { [ClientTypes.Body]: Sequencer.Player } = {}
local intensity = 1

local function find(name: string, character: string?): Library.Sound?
	local own = character and Characters.part(character, "Sounds")
	return (own and own[name]) or Library[name]
end

local function pick(layer: Library.Layer): number
	local count = #layer.Ids
	local index = random:NextInteger(1, count)
	if count > 1 and index == lastOf[layer] then
		index = index % count + 1
	end
	lastOf[layer] = index
	return layer.Ids[index]
end

-- at: a part, a position, or nil for the interface. Groups: Fight, Voice, Music, Interface, World, Scene.
function Sounds.play(name: string, at: (BasePart | Vector3)?, options: Options?)
	local o: Options = options or {}
	local sound = find(name, o.Character)
	if not sound then
		return
	end
	local delay = o.Delay or 0
	local when = os.clock() + delay
	local rank = o.Rank or sound.Rank
	local weight = Speakers.rank(rank, o.Group or sound.Group)
	local last = lastAt[name]
	-- The own hit is heard even if somebody else's has just made the same noise.
	if last and math.abs(when - last.When) < ECHO and weight <= last.Rank then
		return
	end
	lastAt[name] = { When = when, Rank = weight }
	local spread = sound.PitchSpread or SPREAD
	local pitch = (o.Pitch or 1) * (1 + random:NextNumber(-spread, spread))
	for _, layer in sound.Layers do
		local order: Speakers.Order = {
			Id = pick(layer),
			Volume = (layer.Volume or 1) * (o.Volume or 1),
			Pitch = (layer.Pitch or 1) * pitch,
			Group = o.Group or sound.Group,
			Range = sound.Range or RANGE,
			At = at,
			Rank = rank,
		}
		local wait = delay + (layer.Delay or 0)
		if wait > 0 then
			task.delay(wait, Speakers.play, order)
		else
			Speakers.play(order)
		end
	end
end

function Sounds.exists(name: string, character: string?): boolean
	return find(name, character) ~= nil
end

-- A line spoken: two knocks per word in the voice of the character. The words themselves are subtitles.
function Sounds.voice(body: ClientTypes.Body, words: string, group: string?)
	local own = Characters.part(body.Character.Id, "Sounds")
	local voice: Voice = (own and own.Voice) or VOICE
	local _, count = string.gsub(words, "%S+", "")
	local shouted = string.upper(words) == words
	for i = 1, math.min(count * 2, MOST_KNOCKS) do
		task.delay((i - 1) * KNOCK_SECONDS, Speakers.play, {
			Id = voice.Ids[(i - 1) % #voice.Ids + 1],
			Volume = if shouted then 0.75 else 0.5,
			-- The second knock of a word is lower, the last word goes down, as in speaking.
			Pitch = voice.Pitch
				* (if i % 2 == 0 then 0.9 else 1.04)
				* (if i > count * 2 - 2 then 0.88 else 1)
				* (1 + random:NextNumber(-voice.Spread, voice.Spread)),
			Group = group or "Voice",
			Range = 70,
			At = body.Root,
		})
	end
end

--[[
	One piece of music at a time per reason; the highest priority is heard, the others wait. nil ends it.
	Town 0 (Sound/MusicSystem), character select 2, a duel 5; from 10 on it is heard over the music of awakened fighters.
]]
function Sounds.music(reason: string, name: string?, priority: number?)
	local song = if name then Songs[name] else nil
	if not (name and song) then
		music[reason] = nil
	elseif not music[reason] or music[reason].Name ~= name then
		music[reason] = { Name = name, Priority = priority or 0, Player = Sequencer.new(song) }
	end
end

-- How much is going on, 1 to 3: tracks of a song may wait for it.
function Sounds.intensity(level: number)
	intensity = level
end

-- Music of an awakened fighter, heard around the body. Several at once: the nearest is heard.
function Sounds.awakening(body: ClientTypes.Body, on: boolean)
	if on then
		local own = Characters.part(body.Character.Id, "Sounds")
		awakened[body] = Sequencer.new((own and own.Awakening) or Songs.Awakening, body.Root, AWAKENING_RANGE)
	else
		awakened[body] = nil
	end
end

-- For the silence before a hit and in scenes: fight, town and music stop at once. Every reason has to be taken back.
function Sounds.hush(reason: string, on: boolean)
	Speakers.hush(reason, on)
end

-- Whatever this group is playing right now stops. What comes after it is heard.
function Sounds.cut(group: string)
	Speakers.cut(group)
end

local function nearestAwakened(): Sequencer.Player?
	local eye = workspace.CurrentCamera.CFrame.Position
	local found, distance = nil :: Sequencer.Player?, AWAKENING_RANGE
	for body, player in awakened do
		local far = (body.Root.Position - eye).Magnitude
		player.Volume = if body.IsLocal then 1 else Settings.get("OthersMusic")
		if far < distance and player.Volume > 0 then
			found, distance = player, far
		end
	end
	return found
end

RunService.Heartbeat:Connect(function()
	local best: Music?
	for _, one in music do
		if not best or one.Priority > best.Priority then
			best = one
		end
	end
	local nearest = nearestAwakened()
	if nearest and not (best and best.Priority >= OVER_AWAKENED) then
		Sequencer.step(nearest)
	elseif best then
		best.Player.Intensity = intensity
		Sequencer.step(best.Player)
	end
end)

return Sounds
