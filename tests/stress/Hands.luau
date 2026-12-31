--[[
	Hands: people instead of the sparring brain, for tests/stress/mashing: somebody who hammers on the buttons, and somebody who
	knows a single combo and nothing else. They press through Body/InputIntake like everybody, only what they press and when is human:
	a finger is slow, a landed blow is noticed late, and a mistake isn't.
]]

local roblox = require("@lune/roblox")

local ComboWalk = require("../../src/shared/Core/ComboWalk")
local FirstCombo = require("../../src/shared/Core/FirstCombo")
local Route = require("../../src/shared/Core/Route")

local Vector3 = roblox.Vector3

local Hands = {}

export type Hands = { Step: () -> (), Kind: string, Landed: (moveId: string, outcome: string) -> (), Finished: number }

local PUNCH_FROM = 6 -- studs: closer than this one starts swinging
local STAND_AT = 3.5
local MASH_FROM = 14 -- somebody new swings long before they are there
-- What a masher's finger lands on, in shares. The rest are punches.
local SKILL, DASH, BLOCK, JUMP = 0.2, 0.04, 0.04, 0.04
local SKILLS = { "Skill1", "Skill2", "Skill3", "Skill4", "Special" }

local function flat(v: any): any
	return Vector3.new(v.X, 0, v.Z)
end

local function between(random: any, a: number, b: number): number
	return a + (b - a) * random:NextNumber()
end

-- What both of them do with their feet and eyes: at the other one, and stop in front of them.
local function follow(game: any, own: any, other: any): number
	local way = flat(other.Root.Position - own.Root.Position)
	game.Driver.aim(own, other.Root.Position, other)
	game.Driver.walk(own, if way.Magnitude > STAND_AT then way.Unit else Vector3.zero)
	return way.Magnitude
end

function Hands.masher(game: any, own: any, rival: () -> any?): Hands
	local random, next, letGo = game.Random, 0, nil
	return {
		Kind = "Masher",
		Finished = 0,
		Landed = function() end,
		Step = function()
			local other, now = rival(), game.Now()
			if not other or own.State.dead then
				return
			end
			local distance = follow(game, own, other)
			if letGo then
				if now < letGo then
					return
				end
				letGo = nil
				game.Driver.hold(own, "Block", false)
			end
			if now < next or distance > MASH_FROM then
				return
			end
			next = now + between(random, 0.11, 0.24)
			local roll = random:NextNumber()
			if roll < SKILL then
				game.Driver.press(own, SKILLS[random:NextInteger(1, #SKILLS)])
			elseif roll < SKILL + DASH then
				local angle = between(random, 0, 2 * math.pi)
				game.Driver.dash(own, Vector3.new(math.sin(angle), 0, math.cos(angle)))
			elseif roll < SKILL + DASH + BLOCK then
				letGo = now + between(random, 0.2, 0.7)
				game.Driver.hold(own, "Block", true)
			elseif roll < SKILL + DASH + BLOCK + JUMP then
				game.Driver.jump(own)
			else
				game.Driver.press(own, "M1")
			end
		end,
	}
end

--[[
	The combo of shared/Core/FirstCombo, step by step: the next button once the last one has been seen to land. Whoever is down is
	waited for. guards: also blocks when the other one begins something close by, a reaction late, and not always.
]]
function Hands.combo(game: any, own: any, rival: () -> any?, guards: boolean?): Hands
	local random = game.Random
	local steps = FirstCombo.of(own.Character)
	local hands: any = { Kind = if guards then "Combo and block" else "One combo", Finished = 0, Broke = 0 }
	local at, due, lastLanded = 1, 0, -math.huge
	local guardAt, letGo, watched = nil, nil, nil

	local function reaction(): number
		return between(random, 0.1, 0.22)
	end

	function hands.Landed(moveId: string, outcome: string)
		local through = outcome == "Hit" or outcome == "GuardBreak"
		if through and Route.is(own.Character, steps[at], moveId) then
			at += 1
			lastLanded = game.Now()
			due = lastLanded + reaction()
			if at > #steps then
				at = 1
				hands.Finished += 1
				due = lastLanded + between(random, 0.6, 1.1)
			end
		elseif not through and at > 1 then
			at = 1
			due = game.Now() + between(random, 0.3, 0.6)
		end
	end

	function hands.Step()
		local other, now = rival(), game.Now()
		if not other or own.State.dead then
			return
		end
		local distance = follow(game, own, other)
		if letGo then
			if now < letGo then
				return
			end
			letGo = nil
			game.Driver.hold(own, "Block", false)
		end
		if guards and other.Cast ~= watched then
			watched = other.Cast
			if watched and distance < 12 and not own.Cast and random:NextNumber() < 0.6 then
				guardAt = now + between(random, 0.18, 0.32)
			end
		end
		if guardAt and now >= guardAt then
			guardAt = nil
			if not own.Cast and at == 1 then
				letGo = now + between(random, 0.5, 0.9)
				game.Driver.hold(own, "Block", true)
				return
			end
		end
		if at > 1 and now - lastLanded > 1.6 then
			at = 1 -- it has come to nothing
		end
		if now < due or (at == 1 and (distance > PUNCH_FROM or not game.CanBeHit(other))) then
			return
		end
		due = now + between(random, 0.12, 0.2) -- pressed again until it comes
		local button = ComboWalk.button(own.Character, steps[at])
		game.Driver.press(own, if game.IsReady(own, steps[at]) then button else "M1") -- dark on the bar: then the last punch
	end
	return hands
end

return Hands
