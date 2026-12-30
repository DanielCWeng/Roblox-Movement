--!strict
--[[
	MusicLine: how music is written down, for client/Sound/Sequencer. Owner: CORE_KIT. Pure module.
	A track is a line of 16 steps, a sixteenth each: "x" a stroke, "o" a quiet one, "." nothing, a digit from 1 a note of
	Notes. Bars says which line is played in which bar; without it the lines follow each other.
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

local STEPS = 16
local QUIET = 0.45

local MusicLine = { Steps = STEPS }

-- What a track plays at a step: volume share and semitones, or nil.
function MusicLine.note(track: Track, step: number): (number?, number)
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
		return QUIET, 0
	end
	local index = tonumber(sign)
	if index and track.Notes and track.Notes[index] then
		return 1, track.Notes[index]
	end
	return nil, 0
end

return MusicLine
