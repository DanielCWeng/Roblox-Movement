--!strict
-- Both of them at once: the one who fights along, the blow from two sides, the sister as a shot, and their second jump.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Sister = require("../Sister")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local UNDER = CFrame.new(0, -2.8, 0) -- from the middle of a shot to her feet

local function nothing() end

-- A line from each side to whoever stands between them: that is where not to be.
local function bothSides(cue: Cue)
	local body, victim = cue.Body, cue.Victim
	local startup = if cue.Move then cue.Move.Startup else 22
	if not victim then
		return
	end
	Look.sound("BothRun", body.Root)
	local feet = Hands.feet(victim)
	local way = Look.flat(feet - Hands.feet(body))
	cue.Maid:Add(Fx.arrow(feet - way * 13, feet - way * 2.5, 2.4, startup / 60, Look.Of[Sister.styleOf(body.Model)]))
	cue.Maid:Add(Fx.arrow(feet + way * 13, feet + way * 2.5, 2.4, startup / 60, Look.Of[Sister.other(body.Model)]))
	cue:Wait(startup)
	Fx.star(victim.Root.Position - way * 1.4, 4, Look.Of[Sister.styleOf(body.Model)])
	cue:Wait(8)
	Fx.star(victim.Root.Position + way * 1.4, 4, Look.Of[Sister.other(body.Model)])
	Look.sound("OtherSide", victim.Root)
	cue:Wait(12)
	Look.ring(Hands.feet(victim), 1.5, 7, 0.34, { High = 3, Count = 26 })
end

local function catchHer(cue: Cue)
	local startup = if cue.Move then cue.Move.Startup else 22
	Look.sound("UpSheGoes", cue.Body.Root)
	cue:Wait(startup)
	Fx.streaks(cue.Body.Root.CFrame * CFrame.new(0, 2, -2), 9, 6, Look.Paper)
	Fx.ring(cue.Body.Root.CFrame * CFrame.new(0, 2, -2), 8, 0.22, Look.Paper)
end

local function thrown(cue: Cue)
	local body = cue.Body
	local color = Look.Of[Sister.other(body.Model)]
	local tail = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = color, Material = Enum.Material.Neon })
	cue.Maid:Add(function()
		Pool.give(tail)
		Company.thrown[body] = nil
	end)
	local far, before = 0, cue.At.Position
	cue.Data.Each(function(at: CFrame)
		far = math.min(7, far + (at.Position - before).Magnitude)
		before = at.Position
		Company.thrown[body] = at * UNDER
		tail.Size = Vector3.new(0.5, 0.5, math.max(0.05, far))
		tail.CFrame = at * CFrame.new(0, 0, far / 2 + 1)
	end)
end

local function thrownEnds(cue: Cue)
	Fx.star(cue.At.Position, 6, Look.Paper)
	Look.ring(cue.At.Position - Vector3.new(0, 2, 0), 1, 5, 0.26, { High = 2.2, Count = 20 })
	Look.sound("SheLands", cue.At.Position)
end

--[[
	Their second jump: the one who isn't out gives a leg up. For a moment there are her two hands under the foot, then only
	the bars that fall away.
]]
local function hop(cue: Cue)
	local body = cue.Body
	local foot = Hands.feet(body)
	local color = Look.Of[Sister.other(body.Model)]
	local turn = body.Root.CFrame.Rotation
	Look.sound("LegUp", body.Root)
	for side = -1, 1, 2 do
		local hand =
			Pool.take("Block", Vector3.new(0.62, 0.3, 0.9), Pool.Away, { Color = color, Material = Enum.Material.Neon })
		Timeline.add(0.34, function(t)
			local u = Look.out(t * 1.5)
			hand.Size = Vector3.new(0.62, 0.3, 0.9) * (1 - math.max(0, t - 0.6) * 2.4)
			hand.CFrame = CFrame.new(foot)
				* turn
				* CFrame.new(side * (0.36 + u * 0.5), 0.3 - u * 1.8, 0)
				* CFrame.Angles(0, 0, side * u * 0.9)
		end, function()
			Pool.give(hand)
		end)
	end
	Look.ring(foot, 0.6, 2.8, 0.3, { High = 1.2, Count = 14 })
end

return {
	BothSides = bothSides,
	CatchHer = catchHer,
	ThrownSister = thrown,
	ThrownSisterEnd = thrownEnds,
	DoubleJump = hop,
	SisterRests = Company.rests,
	SisterRestsEnd = nothing,
	SisterFights = Company.fights,
	SisterFightsEnd = nothing,
}
