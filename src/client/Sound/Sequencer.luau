--!strict
--[[
	Sequencer: music made of single sounds, note by note, from the patterns in Songs. Owner: CORE_KIT.
	Written ahead by a fraction of a second, so that a slow frame doesn't make it stumble.
]]

local Speakers = require("./Speakers")

--[[
	A track is a line of steps, a sixteenth each: "x" a stroke, "o" a quiet one, "." nothing, a digit or letter a note
	of Notes. Bars: which line is played in which bar; without it the lines follow each other.
]]
export type Track = {
	Id: number,
	Volume: number?,
	Pitch: number?, -- 1 = as recorded
	Notes: { number }?, -- semitones, for "1", "2" ... "9"
	Lines: { string },
	Bars: { number }?,
	From: number?, -- only from this intensity on
}
export type Song = { Bpm: number, Swing: number?, Tracks: { Track } }

export type Player = {
	Song: Song,
	At: BasePart?,
	Range: number,
	Volume: number,
	Intensity: number,
	Group: string,
	NextAt: number,
	Step: number,
}

local STEPS = 16
local AHEAD = 0.1

local Sequencer = {}

function Sequencer.new(song: Song, at: BasePart?, range: number?): Player
	return {
		Song = song,
		At = at,
		Range = range or 90,
		Volume = 1,
		Intensity = 1,
		Group = "Music",
		NextAt = os.clock() + 0.05,
		Step = 0,
	}
end

-- What a track plays at a step: volume share and semitones, or nil. Pure.
function Sequencer.note(track: Track, step: number): (number?, number)
	local bar = math.floor(step / STEPS)
	local line = if track.Bars
		then track.Lines[track.Bars[bar % #track.Bars + 1]]
		else track.Lines[bar % #track.Lines + 1]
	if not line then
		return nil, 0
	end
	local place = step % STEPS % #line + 1
	local sign = string.sub(line, place, place)
	if sign == "x" then
		return 1, 0
	elseif sign == "o" then
		return 0.45, 0
	end
	local index = tonumber(sign)
	if index and track.Notes and track.Notes[index] then
		return 1, track.Notes[index]
	end
	return nil, 0
end

-- Every frame.
function Sequencer.step(player: Player)
	local song = player.Song
	local seconds = 60 / song.Bpm / 4
	local now = os.clock()
	if now - player.NextAt > 1 then
		player.NextAt = now -- the game stood still; don't play everything that was missed
	end
	while player.NextAt < now + AHEAD do
		local late = if player.Step % 2 == 1 then (song.Swing or 0) * seconds else 0
		local delay = math.max(0, player.NextAt + late - now)
		for _, track in song.Tracks do
			local loud, semitones = Sequencer.note(track, player.Step)
			if loud and player.Intensity >= (track.From or 0) and player.Volume > 0.01 then
				task.delay(delay, Speakers.play, {
					Id = track.Id,
					Volume = loud * (track.Volume or 0.5) * player.Volume,
					Pitch = (track.Pitch or 1) * 2 ^ (semitones / 12),
					Group = player.Group,
					Range = player.Range,
					At = player.At,
				})
			end
		end
		player.Step += 1
		player.NextAt += seconds
	end
end

return Sequencer
