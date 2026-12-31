--!strict
--[[
	Bread: a loaf that turns end over end, crumbs that stay on whoever it hit, and those who come for them. The crumbs lie on their
	shoulders for as long as the flock comes back: one look says who has to dash.
]]

local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Flock = require("../Flock")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Loaf = require("../Loaf")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local LOAF = 2.6 -- studs long
local OUT_OF = 7 -- frame at which the loaf comes out from under its wing
local BIRDS, SIZE = 9, 0.95
local STUCK = 10 -- crumbs on them
local LEAVE = 30 -- frames
local LATE = 15 -- frames the server's word that there are crumbs may arrive after the crumbs
local LONGEST = 600

local function throws(cue: Cue)
	local body = cue.Body
	local startup = if cue.Move then cue.Move.Startup else 17
	local loaf = Look.put(Loaf.build(LOAF * 0.8), cue.Maid)
	cue.Maid:Add(Hands.draw(body, startup, function(frame, t)
		local hand = Hands.limb(body, "RightHand").CFrame
		loaf:PivotTo(if frame < OUT_OF or t >= 1 then Pool.Away else hand * CFrame.new(-0.3, -0.9, -0.3))
	end, function()
		loaf:PivotTo(Pool.Away)
	end))
	cue:Wait(startup)
	Look.crumbs(Hands.at(body, "Right"), 6, 11, body.Root.CFrame.LookVector)
end

local function flies(cue: Cue)
	local loaf = Look.put(Loaf.build(LOAF), cue.Maid)
	local spin, shed = 0, 0
	cue.Data.Each(function(at: CFrame, dt: number)
		spin += dt * 13
		shed += dt
		loaf:PivotTo(at * CFrame.Angles(-spin, 0.5, 0))
		if shed > 0.07 then
			shed = 0
			Look.crumbs(at.Position, 1, 3)
		end
	end)
end

local function breaks(cue: Cue)
	local at = cue.At.Position
	Look.sound("LoafBreaks", at)
	Look.crumbs(at, 22, 17)
	Fx.star(at, 3.2, Look.Crumb)
	Fx.ring(cue.At, 7, 0.22, Look.Crust)
end

-- As long as the server says there are crumbs on them.
local function crumbsOn(cue: Cue)
	local victim, owner = Bodies.get(cue.Data.Victim), cue.Body
	if not victim then
		return
	end
	local comesAt = cue.Data.ComesAfter * 60
	local bits: { BasePart } = {}
	for i = 1, STUCK do
		local size = 0.2 + (i % 3) * 0.08
		bits[i] = Pool.take("Block", Vector3.one * size, Pool.Away, {
			Color = if i % 3 == 0 then Look.Crust else Look.Crumb,
		})
	end
	local flock =
		Flock.new(math.ceil(BIRDS * math.max(0.5, cue.Detail)), SIZE, if cue.Detail < 0.6 then "Plain" else "Fine")
	Look.sound("FlockCalled", victim.Root, { Volume = 0.7 })
	local leftAt: number?
	local wasOn = false
	local stop: (() -> ())?
	-- Not in the cue's maid: they stay with their bread long after the throw is over. Not by its owner's clock either:
	-- that of somebody who has left no longer runs.
	stop = Timeline.add(LONGEST / 60, function(t)
		local frame = t * LONGEST
		local on = victim.Model:GetAttribute("Crumbs") == owner.Id
			and victim.Model.Parent ~= nil
			and owner.Model.Parent ~= nil
		wasOn = wasOn or on
		if not on and not leftAt and (wasOn or frame > LATE) then
			leftAt = frame
		end
		local left = if leftAt then frame - leftAt else 0
		if left >= LEAVE and stop then
			stop()
			return
		end
		local hidden = Doubles.isCovered(victim)
		local root = victim.Root.Position
		local middle = CFrame.new(root)
		for i, bit in bits do
			local shoulder = Hands.limb(victim, if i % 2 == 0 then "UpperTorso" else "Head").CFrame
			local where = shoulder
				* CFrame.new(math.sin(i * 2.1) * 0.8, 0.62 + (i % 2) * 0.1, math.cos(i * 2.1) * 0.55)
				* CFrame.Angles(0, i, 0)
			bit.CFrame = if hidden or left > 0 then Pool.Away else where
		end
		local comes = math.clamp((frame - comesAt * 0.35) / (comesAt * 0.65), 0, 1)
		local goes = left / LEAVE
		for i = 1, flock.Count do
			if hidden or comes <= 0 then
				flock.Hide(i)
				continue
			end
			-- They hang round them on beating wings and dart in one after the other.
			local round = i / flock.Count * math.pi * 2 + frame * 0.03
			local dart = math.max(0, math.sin(frame * 0.19 + i * 1.7)) ^ 3
			local far = 3.3 - 1.8 * dart + (1 - comes) * 17 + goes * 15
			local high = 1.3 + (i % 3) * 0.9 - dart * 0.6 + (1 - comes) ^ 2 * 14 + goes * goes * 18
			local place = middle * CFrame.new(math.sin(round) * far, high, math.cos(round) * far)
			local goal = if goes > 0 then place.Position * 2 - root else root + Vector3.new(0, 1.2, 0)
			flock.Put(i, CFrame.lookAt(place.Position, goal), Flock.flap(frame / 60, i, 32), dart * 0.8)
		end
		flock.Show()
	end, function()
		for _, bit in bits do
			Pool.give(bit)
		end
		flock.Give()
	end)
end

local function peck(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	if victim then
		local at = victim.Root.Position + Vector3.new(0, 1.4, 0)
		Look.sound("PeckOne", victim.Root)
		Fx.star(at, 1.7, Look.Orange)
		Look.crumbs(at, 3, 9)
	end
end

-- Shaken off: everything it was covered in goes everywhere.
local function gone(cue: Cue)
	local victim = Bodies.get(cue.Data.Victim)
	if victim and cue.Data.Shaken then
		Look.crumbs(victim.Root.Position + Vector3.new(0, 1, 0), 16, 15)
		Look.sound("CrumbsFall", victim.Root)
	end
end

return {
	Bread = throws,
	Loaf = flies,
	LoafEnd = breaks,
	CrumbsOn = crumbsOn,
	CrumbPeck = peck,
	CrumbsGone = gone,
}
