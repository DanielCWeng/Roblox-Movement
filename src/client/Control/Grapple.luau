--!strict
--[[
	Grapple: the own cord before the server has answered: what a thrown one turns into, and letting go of it.
	The rule is Core/HookChoice and the server decides by the same one; if it comes to something else, its message counts.
	This is for every move with Hold in its data; no character is named here.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Grip = require("./Grip")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local HookChoice = require("@game/ReplicatedStorage/Shared/Core/HookChoice")
local Own = require("./Own")
local OwnCast = require("./OwnCast")
local Tries = require("./Tries")

local Grapple = {}

local SLACK = Config.Feel.Cord.Slack

local chosen: { Cast: Own.Cast?, Into: string? } = {}
local jumps = false -- off, as soon as the server has named the cast

local function buttonOf(cast: Own.Cast): string
	return `Skill{table.find(Own.Slots, cast.Began) or 0}`
end

local function hangs(cast: Own.Cast): boolean
	local first = cast.Move.Motion and cast.Move.Motion[1]
	return first ~= nil and first.Kind == "Swing"
end

-- Where the cord of this button would catch; nil for every other button.
function Grapple.aim(button: string): Vector3?
	local grip = Grip.rulesOf(button) and Grip.now()
	return if grip then grip.At else nil
end

local function choose(cast: Own.Cast, held: boolean)
	local move, own = cast.Move, Own.Body
	local rules = (move.Params :: any).Rope
	chosen.Cast, chosen.Into = cast, nil
	if not own then
		return
	end
	local here, point, arena = own.Root.Position, cast.Point, own.Model:GetAttribute("Arena")
	local into = HookChoice.choose(move, {
		Held = held,
		Swings = Own.Swings,
		CanSwing = point ~= nil and Grips.check(here, point, rules, arena, SLACK),
		HasTarget = cast.Target ~= nil,
		HasWall = point ~= nil
			and Grips.check(here, point, { Range = rules.Range, Least = rules.PullLeast }, arena, SLACK),
	})
	if not into then
		return
	end
	if into == move.Hold then
		jumps = false
		Own.Swings += 1
	end
	chosen.Into = into
	OwnCast.turn(Tries.known(into, nil, cast.Target and cast.Target.Id))
	OwnCast.Turned(cast.Id, into, cast.Target)
end

-- Is this what the server says too? Then there is nothing to do.
function Grapple.guessed(cast: Own.Cast, moveId: string): boolean
	return chosen.Cast == cast and chosen.Into == moveId
end

-- Every frame, before the cast itself goes on.
function Grapple.step(isHeld: (string) -> boolean)
	local rules
	for i in Own.Slots do
		rules = rules or Grip.rulesOf(`Skill{i}`)
	end
	Grip.step(rules)
	local cast = Own.Cast
	if not cast then
		return
	elseif cast.Move.Hold and chosen.Cast ~= cast and Own.castFrame() > cast.Move.Startup then
		choose(cast, isHeld(buttonOf(cast)))
	elseif hangs(cast) and cast.Id > 0 and (jumps or not isHeld(buttonOf(cast))) then
		OwnCast.leave(jumps)
	end
end

-- Jump, on a cord: off it, upwards. True: the press was for that; the second jump is still there afterwards.
function Grapple.jump(): boolean
	local cast = Own.Cast
	jumps = cast ~= nil and hangs(cast)
	if cast and jumps and cast.Id > 0 then
		OwnCast.leave(true)
	end
	return jumps
end

return Grapple
