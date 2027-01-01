--!strict
--[[
	Good Game: the open hand over somebody she has knocked down. It waits as long as the offer lasts, reaches out when both stand
	still, and if they do so long enough, two hands meet and nobody has lost anything.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Offer = { Hand: Model, Taken: number?, Need: number, Ends: number, Stop: () -> () }

local OVER = Vector3.new(0, 5.2, 0) -- over a head
local DOTS = 10 -- round the hand: what is left of the time
local DOT_RING = 1.7
local MOST = 12 -- seconds; the server says when it is over

local offers: { [string]: Offer } = {}

local function key(cue: Cue): string
	return `{cue.Body.Id}/{cue.Data.Victim}`
end

local function stop(name: string)
	local offer = offers[name]
	if offer then
		offers[name] = nil
		offer.Stop()
	end
end

local function offer(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	if not victim then
		return
	end
	local name = key(cue)
	stop(name)
	local hand = Look.put(Props.hand())
	local dots: { BasePart } = {}
	for i = 1, DOTS do
		dots[i] =
			Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk, Material = Enum.Material.Neon })
	end
	local began, seconds = os.clock(), cue.Data.Seconds or 4
	local it: Offer = { Hand = hand, Taken = nil, Need = 0.8, Ends = began + seconds, Stop = function() end }
	offers[name] = it
	Look.sound("Offer", victim.Root)
	it.Stop = Timeline.add(MOST, function()
		if Bodies.get(body.Id) ~= body or Bodies.get(victim.Id) ~= victim then
			stop(name) -- one of them has left: nobody will say that the offer is over
			return
		end
		local now = os.clock()
		if Doubles.isCovered(body) or Doubles.isCovered(victim) or not victim.Model.Parent then
			hand:PivotTo(Pool.Away)
			for _, dot in dots do
				dot.CFrame = Pool.Away
			end
			return
		end
		local at = victim.Root.Position + OVER
		local toHer = Look.flat(body.Root.Position - at)
		local eye = Look.flat(workspace.CurrentCamera.CFrame.Position - at)
		local pop = Look.pop((now - began) / 0.3)
		local taken = if it.Taken then math.clamp((now - it.Taken) / it.Need, 0, 1) else 0
		-- It waves until somebody takes it; then it comes down to be shaken.
		local wave = if it.Taken then 0 else 0.28 * math.sin((now - began) * 7)
		hand:ScaleTo(math.max(0.02, pop * (1 - 0.15 * taken)))
		hand:PivotTo(
			CFrame.lookAlong(at + toHer * 2.4 * Look.smooth(taken) - Vector3.new(0, 2.6 * Look.smooth(taken), 0), eye)
				* CFrame.Angles(0, 0, wave - math.rad(80) * Look.smooth(taken))
		)
		local left = math.clamp((it.Ends - now) / seconds, 0, 1)
		for i, dot in dots do
			local filled = if it.Taken then i / DOTS <= taken else i / DOTS <= left + 0.001
			local angle = i / DOTS * math.pi * 2
			dot.Color = if it.Taken then Look.Pink else Look.Milk
			dot.Size = Vector3.one * (if filled then 0.26 else 0.1)
			dot.CFrame = CFrame.lookAlong(at, eye)
				* CFrame.new(math.sin(angle) * DOT_RING, math.cos(angle) * DOT_RING + 0.2, 0.2)
				* CFrame.Angles(0, 0, math.pi / 4)
		end
	end, function()
		hand:Destroy()
		for _, dot in dots do
			Pool.give(dot)
		end
	end)
end

local function taken(cue: Cue)
	local it = offers[key(cue)]
	if it then
		it.Taken, it.Need = os.clock(), cue.Data.Seconds or 0.8
		if cue.Victim then
			Look.sound("OfferTaken", cue.Victim.Root)
		end
	end
end

local function shy(cue: Cue)
	local it = offers[key(cue)]
	if it then
		it.Taken = nil
	end
end

local function ends(cue: Cue)
	stop(key(cue))
end

local function meet(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	stop(key(cue))
	if not victim then
		return
	end
	local a, b = body.Root.Position, victim.Root.Position
	local middle = (a + b) / 2 + Vector3.new(0, 1.2, 0)
	Look.sound("HandsMeet", middle)
	Fx.star(middle, 5, Look.Pink)
	Fx.ring(Fx.down(Look.floor(middle) + Vector3.new(0, 0.3, 0)), 12, 0.4, Look.Pink)
	for i = 1, 5 do
		local heart = Look.put(Props.heart(if i % 2 == 0 then Look.Milk else Look.Pink))
		local angle = i / 5 * math.pi * 2
		local size = 0.8 + 0.25 * (i % 3)
		Timeline.add(1.1, function(t)
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 2.6 * Look.out(t)
			local at = middle + out + Vector3.new(0, 4.4 * Look.out(t) + 0.2 * math.sin(t * 9 + i), 0)
			heart:ScaleTo(math.max(0.02, size * Look.pop(t * 5) * math.clamp((1 - t) * 3, 0, 1)))
			heart:PivotTo(
				CFrame.lookAlong(at, Look.flat(workspace.CurrentCamera.CFrame.Position - at))
					* CFrame.Angles(0, 0, 0.3 * math.sin(t * 6 + i))
			)
		end, function()
			heart:Destroy()
		end, i * 0.04)
	end
end

return { Offer = offer, OfferTaken = taken, OfferShy = shy, OfferEnds = ends, HandsMeet = meet }
