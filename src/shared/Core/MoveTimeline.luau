--!strict
--[[
	MoveTimeline: where an action is in its startup / active / recovery phases at a given time.

	Supports pauses (hitstop freezes the attacker's timeline) and extra startup (Gotham's passive tell
	delays a repeated move so the warning shows before it fires).
	Pure module: times are plain numbers (seconds on the combat clock).
]]

local MoveTimeline = {}

export type Pause = { From: number, To: number }

export type Timeline = {
	start: number,
	fps: number,
	startup: number, -- frames
	active: number, -- frames
	recovery: number, -- frames
	extraStartup: number, -- seconds added before the active frames
	pauses: { Pause },
}

export type Phase = "Startup" | "Active" | "Recovery" | "Done"

function MoveTimeline.new(
	start: number,
	startup: number,
	active: number,
	recovery: number,
	fps: number,
	extraStartup: number?
): Timeline
	return {
		start = start,
		fps = fps,
		startup = startup,
		active = active,
		recovery = recovery,
		extraStartup = extraStartup or 0,
		pauses = {},
	}
end

-- Freeze the timeline from `from` for `duration` seconds. Overlapping pauses merge.
function MoveTimeline.addPause(tl: Timeline, from: number, duration: number)
	if duration <= 0 then
		return
	end
	local to = from + duration
	local last = tl.pauses[#tl.pauses]
	if last and from <= last.To then
		last.To = math.max(last.To, to)
	else
		table.insert(tl.pauses, { From = from, To = to })
	end
end

-- Seconds of "move time" that have passed by `now`, excluding paused time.
function MoveTimeline.elapsed(tl: Timeline, now: number): number
	local raw = now - tl.start
	if raw <= 0 then
		return 0
	end
	local paused = 0
	for _, p in tl.pauses do
		local a = math.max(p.From, tl.start)
		local b = math.min(p.To, now)
		if b > a then
			paused += b - a
		end
	end
	return math.max(0, raw - paused)
end

function MoveTimeline.startupSeconds(tl: Timeline): number
	return tl.startup / tl.fps + tl.extraStartup
end

function MoveTimeline.activeEndSeconds(tl: Timeline): number
	return MoveTimeline.startupSeconds(tl) + tl.active / tl.fps
end

function MoveTimeline.totalSeconds(tl: Timeline): number
	return MoveTimeline.activeEndSeconds(tl) + tl.recovery / tl.fps
end

-- Tolerance so exact frame boundaries are not lost to floating-point rounding.
local EPS = 1e-7

function MoveTimeline.phase(tl: Timeline, now: number): Phase
	local e = MoveTimeline.elapsed(tl, now) + EPS
	if e < MoveTimeline.startupSeconds(tl) then
		return "Startup"
	elseif e < MoveTimeline.activeEndSeconds(tl) then
		return "Active"
	elseif e < MoveTimeline.totalSeconds(tl) then
		return "Recovery"
	end
	return "Done"
end

-- Move-time remaining until the action ends (ignores future pauses).
function MoveTimeline.remaining(tl: Timeline, now: number): number
	return math.max(0, MoveTimeline.totalSeconds(tl) - MoveTimeline.elapsed(tl, now))
end

-- Convert a move-time offset (seconds since start, excluding pauses) into a clock time, given pauses so far.
function MoveTimeline.clockTimeOf(tl: Timeline, moveSeconds: number): number
	local t = tl.start + moveSeconds
	for _, p in tl.pauses do
		if p.From < t then
			t += p.To - p.From
		end
	end
	return t
end

return MoveTimeline
