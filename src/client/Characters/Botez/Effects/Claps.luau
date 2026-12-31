--!strict
--[[
	The clap. Palms meet: one white star, one ring in pink and one in teal, and from that moment the other sister stands
	there. Held, a ring closes round both of them first, so that whoever is about to be moved sees it coming.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Own = require("../../../Control/Own")
local Sister = require("../Sister")

type Cue = ClientTypes.Cue

local RING_FROM, RING_TO = 6.5, 1.6 -- studs: the rings that ask whether you'll dodge
local LAST_CHANCE = 3 / 60 -- seconds before they change places: a dodge from then on is too late
local SHORTEST = 0.12
local CHEST = Vector3.new(0, 3, 0)

--[[
	The buttons of the other sister count on their own screen from the moment she is out, not a round trip later: a quick press
	after the clap means her skill. Let go early it is the sisters who change; held, it isn't.
]]
local function foresee(other: string)
	local cast = Own.Cast
	if not cast or (cast.MoveId ~= "Clap" and cast.MoveId ~= "YourTurn") then
		return
	end
	task.spawn(function()
		local params: any = cast.Move.Params
		while Own.Cast == cast and (Own.castFrame() <= cast.Move.Startup or Own.Down.Special) do
			if Own.castFrame() >= params.HoldFrames then
				return -- held long enough: that is the clap with them, if the server finds anybody
			end
			task.wait()
		end
		local body = Own.Body
		if not body or Own.Cast ~= cast then
			return
		end
		Own.Style = other
		if body.Model:GetAttribute("Awake") ~= true then
			local slots = table.clone(Own.Slots)
			for i, id in (body.Character.Styles :: any)[other].Slots do
				slots[i] = id
			end
			Own.Slots = slots
		end
	end)
end

local function begins(cue: Cue)
	if cue.Mine then
		foresee(Sister.other(cue.Body.Model))
	end
	cue:Wait(if cue.Move then cue.Move.Startup else 4)
	local hands = Hands.between(cue.Body)
	Look.sound("Clap", cue.Body.Root)
	Fx.star(hands, 3.4, Look.Paper)
	Fx.ring(CFrame.new(hands) * cue.Body.Root.CFrame.Rotation, 6, 0.2, Look.Pink)
	Fx.ring(CFrame.new(hands) * cue.Body.Root.CFrame.Rotation, 4.2, 0.26, Look.Teal)
end

-- The server's word on whether it was in time: then it rings louder and comes back sooner.
local function heard(cue: Cue)
	if cue.Data.InTime then
		local hands = Hands.between(cue.Body)
		Look.sound("ClapInTime", cue.Body.Root)
		Fx.star(hands, 5.2, Look.Brass)
		Fx.streaks(CFrame.new(hands), 8, 3, Look.Paper)
	end
end

local function changed(cue: Cue)
	local body, data = cue.Body, cue.Data
	local from, to = data.From.Position, data.To.Position
	local color = Look.Of[data.Who] or Look.Pink
	local before = if data.Who == "Elder" then Look.Pink else Look.Teal
	Look.column(to, color)
	if data.Moved then
		Look.column(from, before)
		Look.line(from + CHEST, to + CHEST, 0.34, 0.16, color)
	end
	Look.ring(to, 1.2, 3.6, 0.26, { High = 1.1, Count = 16, Color = color })
	Fx.afterimage(body, before, 0.2)
	Look.sound(if data.Who == "Elder" then "ElderIn" else "YoungerIn", body.Root)
end

local function rings(cue: Cue)
	local victim = cue.Victim
	local seconds = (cue.Data.Frames or 20) / 60
	local function straight(t: number): number
		return t
	end
	for _, one in { cue.Body, victim or cue.Body } do
		-- It shuts for whoever is asked at the moment when their dodge still reaches the server in time.
		local shuts = if one.IsLocal and not cue.Mine
			then math.max(SHORTEST, seconds - LAST_CHANCE - Look.ping())
			else seconds
		cue.Maid:Add(Look.ring(Hands.feet(one), RING_FROM, RING_TO, shuts, { High = 0.9, Fades = false }, straight))
		cue.Maid:Add(Fx.square(Fx.down(Hands.feet(one) + Vector3.new(0, 0.1, 0)), 4, shuts, Look.Paper, {}))
	end
	Look.sound("ClapHeld", cue.Body.Root)
	if victim then
		Look.sound("ClapHeld", victim.Root)
	end
end

local function missed(cue: Cue)
	if cue.Victim then
		Look.sound("ClapMissed", cue.Victim.Root)
		Fx.squares(CFrame.new(Hands.feet(cue.Victim) + Vector3.new(0, 1, 0)), 6, 9, Look.Paper)
	end
end

local function traded(cue: Cue)
	local from, to = cue.Data.From.Position, cue.Data.To.Position
	Look.sound("Clap", cue.Body.Root)
	Look.sound("ClapTraded", cue.Body.Root)
	Look.column(from, Look.Teal, 0.32)
	Look.column(to, Look.Pink, 0.32)
	Look.line(from + CHEST, to + CHEST, 0.5, 0.22, Look.Pink)
	Look.line(to + CHEST * 0.6, from + CHEST * 0.6, 0.5, 0.22, Look.Teal)
	for _, floor in { from, to } do
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 9, 0.24, Look.Paper)
	end
end

local function nothing() end

return {
	-- The cue called Clap comes twice: with the press, and from the server with whether it was in time.
	Clap = function(cue: Cue)
		if cue.Data.InTime == nil then
			begins(cue)
		else
			heard(cue)
		end
	end,
	YourTurn = begins,
	ClapOther = nothing,
	Changed = changed,
	ClapRings = rings,
	ClapMissed = missed,
	ClapTraded = traded,
}
