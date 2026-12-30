--!strict
--[[
	ShotList: which shot of a scene runs at a moment, and where its camera and figures are then. Owner: CORE_KIT.
	Pure module, in the scene's own coordinates: the same time always gives the same picture.
]]

local KeyframeSampler = require("./KeyframeSampler")
local Types = require("../Types")

export type Entry = { Shot: Types.Shot, Index: number, From: number, Seconds: number }
export type View = { Pos: Types.Vec, Look: Types.Vec, Fov: number, Roll: number }

local ShotList = {}

function ShotList.of(scene: Types.Scene, short: boolean): { Entry }
	local list: { Entry } = {}
	local at = 0
	local function add(index: number, seconds: number)
		table.insert(list, { Shot = scene.Shots[index], Index = index, From = at, Seconds = seconds })
		at += seconds
	end
	if short then
		for _, entry in scene.Short do
			add(entry.Shot, entry.Seconds)
		end
	else
		for index, shot in scene.Shots do
			add(index, shot.Seconds)
		end
	end
	return list
end

function ShotList.length(list: { Entry }): number
	local last = list[#list]
	return last.From + last.Seconds
end

-- The position in the list and the seconds since that shot began. Before the start the first one, after the end the last.
function ShotList.at(list: { Entry }, t: number): (number, number)
	for i = #list, 2, -1 do
		if t >= list[i].From then
			return i, math.min(t - list[i].From, list[i].Seconds)
		end
	end
	return 1, math.clamp(t, 0, list[1].Seconds)
end

local function mix(a: Types.Vec, b: Types.Vec, u: number): Types.Vec
	return { a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u }
end

local function ease(shot: Types.Shot, u: number): number
	return if shot.Ease == "Hold" then 0 else KeyframeSampler.ease(shot.Ease, u)
end

local function between(from: Types.CameraKey, to: Types.CameraKey, u: number): View
	return {
		Pos = mix(from.Pos, to.Pos, u),
		Look = mix(from.Look, to.Look, u),
		Fov = from.Fov + (to.Fov - from.Fov) * u,
		Roll = (from.Roll or 0) + ((to.Roll or 0) - (from.Roll or 0)) * u,
	}
end

local function alongKeys(shot: Types.Shot, t: number): View
	local before: Types.CameraKey, beforeAt: number = shot.From :: any, 0
	local stops: { Types.CameraStop } = shot.Keys or {} :: any
	for _, key in stops do
		if t < key.At then
			local u = (t - beforeAt) / (key.At - beforeAt)
			return between(before, key, if key.Ease == "Hold" then 0 else KeyframeSampler.ease(key.Ease or "InOut", u))
		end
		before, beforeAt = key, key.At
	end
	return between(before, before, 0)
end

-- nil for a hand-back, which has no camera of its own.
function ShotList.view(entry: Entry, t: number): View?
	local from, to = entry.Shot.From, entry.Shot.To
	if not from then
		return nil
	elseif entry.Shot.Keys then
		return alongKeys(entry.Shot, t)
	end
	local u = ease(entry.Shot, math.clamp(t / entry.Seconds, 0, 1))
	return between(from, to or from, u)
end

-- Feet and turn (degrees) of one of the cast. nil: not in the picture. "Mark": nothing is said, they stand on their mark.
function ShotList.stand(entry: Entry, index: number, t: number): (Types.Vec | "Mark" | nil, number)
	local stand = entry.Shot.Stand
	if not stand then
		return "Mark", 0
	end
	local key = stand[index]
	if not key then
		return nil, 0
	elseif type(key) ~= "table" then
		return "Mark", 0
	end
	local u = math.clamp(t / entry.Seconds, 0, 1)
	local yaw = key.Yaw or 0
	return if key.To then mix(key.At, key.To, u) else key.At, yaw + ((key.ToYaw or yaw) - yaw) * u
end

return ShotList
