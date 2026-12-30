--!strict
--[[
	Flights: draws what flies and walks by itself: shots and minions. Owner: CORE_KIT.
	Where they are is computed here; what they look like is the character's effect named by `Look`. It gets
	cue.Data.Each(function(at, dt)), called in every frame with the place, and for minions cue.Data.Said(function(cue, data)).
	When it is over, `<Look>End` runs where it ended, with the victim if there is one.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Cues = require("./Cues")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body
type Draw = (CFrame, number) -> ()

type Thing = {
	Owner: Body,
	Look: string,
	Maid: ClientTypes.Maid,
	Each: { Draw },
	At: CFrame,
}
type Shot = Thing & {
	Velocity: Vector3,
	Speed: number,
	Gravity: number,
	Left: number, -- studs until it is out of range
	Behind: number, -- seconds the picture is behind the server; worn off by flying a little faster
	Off: Vector3, -- after a turn: where the picture still is, seen from the true place
	Last: number,
}
type Minion = Thing & { Goal: CFrame, Heard: { (string, any) -> () } }

local MOST_BEHIND = 0.25
local CATCH_UP = 0.35 -- share of extra speed
local LATE_LIFE = 0.4 -- seconds a shot may wait for the server's word at the end of its range

local Flights = {}

local shots: { [number]: Shot } = {}
local minions: { [number]: Minion } = {}

local function show(thing: Thing, fallback: string, data: { [string]: any })
	data.Each = function(draw: Draw)
		table.insert(thing.Each, draw)
		draw(thing.At, 0)
	end
	Cues.run({
		Body = thing.Owner,
		Name = if Cues.has(thing.Owner.Character.Id, thing.Look) then thing.Look else fallback,
		At = thing.At,
		Mine = thing.Owner.IsLocal,
		Maid = thing.Maid,
		Data = data,
	})
end

local function over(thing: Thing, fallback: string, victim: Body?, data: { [string]: any })
	thing.Maid:Clean()
	Cues.run({
		Body = thing.Owner,
		Name = if Cues.has(thing.Owner.Character.Id, thing.Look .. "End") then thing.Look .. "End" else fallback,
		At = thing.At,
		Mine = thing.Owner.IsLocal or (victim ~= nil and victim.IsLocal),
		Victim = victim,
		Data = data,
	})
end

function Flights.shoot(owner: Body, m: any)
	local shot: Shot = {
		Owner = owner,
		Look = m.Look,
		Maid = Trove.new() :: any,
		Each = {},
		At = m.From,
		Velocity = m.From.LookVector * m.Speed,
		Speed = m.Speed,
		Gravity = m.Gravity,
		Left = m.Range,
		Behind = math.clamp(workspace:GetServerTimeNow() - m.At, 0, MOST_BEHIND),
		Off = Vector3.zero,
		Last = Bodies.time(owner),
	}
	shots[m.Shot] = shot
	show(shot, "Shot", { Speed = m.Speed, Range = m.Range })
end

function Flights.turnShot(m: any)
	local shot = shots[m.Shot]
	if shot then
		shot.Off += shot.At.Position - m.From.Position
		shot.At = m.From
		shot.Velocity = m.From.LookVector * shot.Speed
		shot.Owner = Bodies.get(m.Fighter) or shot.Owner
		shot.Last = Bodies.time(shot.Owner)
		shot.Behind = math.clamp(workspace:GetServerTimeNow() - m.At, 0, MOST_BEHIND)
	end
end

function Flights.endShot(m: any)
	local shot = shots[m.Shot]
	if shot then
		shots[m.Shot] = nil
		shot.At = m.At
		over(shot, "ShotEnd", if m.Victim then Bodies.get(m.Victim) else nil, {})
	end
end

function Flights.summon(owner: Body, m: any)
	local minion: Minion = {
		Owner = owner,
		Look = m.Look,
		Maid = Trove.new() :: any,
		Each = {},
		At = m.At,
		Goal = m.At,
		Heard = {},
	}
	minions[m.Minion] = minion
	show(minion, "Minion", {
		Radius = m.Radius,
		Height = m.Height,
		Said = function(hear)
			table.insert(minion.Heard, hear)
		end,
	})
end

-- Several places at once, 15 times a second.
function Flights.moveMinions(m: any)
	for i, id in m.Ids do
		if minions[id] then
			minions[id].Goal = m.At[i]
		end
	end
end

function Flights.sayMinion(m: any)
	local minion = minions[m.Minion]
	if minion then
		for _, hear in minion.Heard do
			task.spawn(hear, m.Cue, m.Data or {})
		end
		Cues.run({
			Body = minion.Owner,
			Name = m.Cue,
			At = minion.At,
			Mine = minion.Owner.IsLocal,
			Maid = minion.Maid,
			Data = m.Data,
		})
	end
end

function Flights.endMinion(m: any)
	local minion = minions[m.Minion]
	if minion then
		minions[m.Minion] = nil
		if m.Reason == "Left" then -- gone with its owner, out of our sight
			minion.Maid:Clean()
		else
			over(minion, "ShotEnd", nil, { Reason = m.Reason })
		end
	end
end

local function stepShot(id: number, shot: Shot, dt: number)
	local now = Bodies.time(shot.Owner)
	local passed = math.max(0, now - shot.Last)
	shot.Last = now
	local extra = math.min(shot.Behind, passed * CATCH_UP)
	shot.Behind -= extra
	passed += extra
	shot.Off *= math.exp(-14 * dt)
	if shot.Left > 0 then
		shot.Velocity -= Vector3.new(0, shot.Gravity * passed, 0)
		local way = shot.Velocity * passed
		shot.Left -= way.Magnitude
		shot.At = CFrame.lookAlong(shot.At.Position + way, shot.Velocity.Unit)
	else
		shot.Left -= dt
		if shot.Left < -LATE_LIFE then
			shots[id] = nil
			shot.Maid:Clean()
			return
		end
	end
	for _, draw in shot.Each do
		draw(shot.At + shot.Off, passed)
	end
end

function Flights.step(dt: number)
	for id, shot in shots do
		stepShot(id, shot, dt)
	end
	local share = 1 - math.exp(-16 * dt)
	for _, minion in minions do
		minion.At = minion.At:Lerp(minion.Goal, share)
		for _, draw in minion.Each do
			draw(minion.At, dt)
		end
	end
end

function Flights.forget(body: Body)
	for id, shot in shots do
		if shot.Owner == body then
			shots[id] = nil
			shot.Maid:Clean()
		end
	end
	for id, minion in minions do
		if minion.Owner == body then
			minions[id] = nil
			minion.Maid:Clean()
		end
	end
end

return Flights
