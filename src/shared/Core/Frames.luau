--!strict
--[[
	Frames: conversions between frame counts (at Config.Feel.FPS) and seconds.

	Frame numbering convention used everywhere in this project:
	  frame 1 is the first frame of an action and covers the time [0, 1/fps).
	  "frames 3-12" therefore covers [2/fps, 12/fps).
	Pure module: no Roblox APIs.
]]

local Frames = {}

export type Window = { From: number, To: number }

function Frames.toSeconds(frames: number, fps: number): number
	return frames / fps
end

function Frames.toFrames(seconds: number, fps: number): number
	return seconds * fps
end

-- Convert an inclusive 1-based frame window {From, To} into a [start, finish) time window relative to the action start.
function Frames.windowToSeconds(window: Window, fps: number): (number, number)
	return (window.From - 1) / fps, window.To / fps
end

-- Which 1-based frame is `elapsed` seconds into an action?
function Frames.frameAt(elapsed: number, fps: number): number
	-- Small epsilon so that exact frame boundaries land in the next frame consistently.
	return math.floor(elapsed * fps + 1e-6) + 1
end

return Frames
