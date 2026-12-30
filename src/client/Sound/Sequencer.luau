--!strict
--[[
	Sequencer: music made of single sounds, note by note, from the patterns in Songs. Owner: CORE_KIT.
	Written ahead by a fraction of a second, so that a slow frame doesn't make it stumble.
]]

local MusicLine = require("@game/ReplicatedStorage/Shared/Core/MusicLine")
local Speakers = require("./Speakers")

export type Track = MusicLine.Track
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
			local loud, semitones = MusicLine.note(track, player.Step)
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
