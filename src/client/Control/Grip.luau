--!strict
--[[
	Grip: where a cord would catch right now, for moves with Params.Rope. What the middle of the screen points at comes first;
	if a cord can't swing from there, it feels for something higher in the direction of the camera, so that nobody has to aim
	at a roof exactly. One place serves both: hold to swing from it, tap to be pulled to it.
]]

local Aim = require("./Aim")
local Camera = require("../View/Camera")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Grips = require("@game/ReplicatedStorage/Shared/Grips")
local Own = require("./Own")
local Rope = require("@game/ReplicatedStorage/Shared/Core/Rope")

export type Grip = { At: Vector3, Swings: boolean }

local Rules = Config.Feel.Cord

local Grip = {}

local best: { At: Vector3, Cost: number }? -- of the search that is going on
local found: Grip?
local turn = 0 -- which part of the search is due

local function costOf(way: Vector3, look: Vector3): number
	local flat = Vector3.new(way.X, 0, way.Z)
	local ahead = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.1 or ahead.Magnitude < 0.01 then
		return 90
	end
	local aside = math.deg(flat:Angle(ahead))
	local up = math.deg(math.atan2(way.Y, flat.Magnitude))
	local wanted = math.max(Rules.BestRise, math.deg(math.asin(math.clamp(look.Y, -1, 1))))
	return aside
		+ math.abs(up - wanted) * Rules.RiseWeight
		- math.min(way.Magnitude, Rules.LongEnough) * Rules.LengthWeight
end

local function offer(at: Vector3, here: Vector3, look: Vector3, rules: Rope.Rules)
	local way = at - here
	if Rope.reaches(rules, way.X, way.Y, way.Z) then
		local cost = costOf(way, look)
		if not best or cost < best.Cost then
			best = { At = at, Cost = cost }
		end
	end
end

-- One fan of lines from the body, at one height over the horizon.
local function feel(here: Vector3, look: Vector3, rise: number, rules: Rope.Rules)
	local ahead = Vector3.new(look.X, 0, look.Z).Unit
	for _, aside in Rules.Asides do
		local flat = CFrame.Angles(0, math.rad(aside), 0):VectorToWorldSpace(ahead)
		local way = flat * math.cos(math.rad(rise)) + Vector3.new(0, math.sin(math.rad(rise)), 0)
		local hit, holds = Grips.look(here, way * rules.Range)
		if hit and holds then
			offer(hit.Position, here, look, rules)
		end
	end
end

-- Of the places somebody has put up: the one nearest to the middle of the screen.
local function tagged(here: Vector3, look: Vector3, rules: Rope.Rules, arena: any): Vector3?
	local nearest, least = nil, Rules.TaggedDegrees
	for _, part in Grips.tagged(arena) do
		local degrees = costOf(part.Position - here, look)
		local way = part.Position - here
		if degrees < least and Rope.reaches(rules, way.X, way.Y, way.Z) then
			nearest, least = part.Position, degrees
		end
	end
	return nearest
end

local function search(rules: Rope.Rules): Grip?
	local own = Own.Body
	local look = Camera.look()
	if not own or Vector3.new(look.X, 0, look.Z).Magnitude < 0.01 then
		return nil
	end
	local here, arena = own.Root.Position, own.Model:GetAttribute("Arena")
	local up = tagged(here, look, rules, arena)
	if up then
		return { At = up, Swings = true }
	end
	local point = Aim.point()
	local clear = Grips.check(here, point, { Range = rules.Range, Least = rules.PullLeast }, arena)
	if clear and point.Y - here.Y >= rules.Least then
		return { At = point, Swings = true }
	end
	turn = turn % #Rules.Rises + 1
	if turn == 1 then
		-- What was found last time stays unless something is clearly better: the mark must not flicker.
		local kept = found and found.Swings and found.At
		best = nil
		if kept and Grips.check(here, kept :: Vector3, rules, arena) then
			offer(kept :: Vector3, here, look, rules)
			if best then
				best.Cost -= Rules.KeepDegrees
			end
		end
	end
	feel(here, look, Rules.Rises[turn], rules)
	if best and best.Cost <= Rules.MostDegrees then
		if turn == #Rules.Rises or not (found and found.Swings) then
			return { At = best.At, Swings = true }
		end
		return found
	elseif turn < #Rules.Rises and found and found.Swings then
		return found
	end
	return if clear then { At = point, Swings = false } else nil
end

-- The numbers of the cord on this button, if there is one.
function Grip.rulesOf(button: string): Rope.Rules?
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	local id = index and Own.Slots[index]
	local move = id and Own.Body and Own.Body.Character.Moves[id]
	return if move and move.Hold and move.Params then move.Params.Rope else nil
end

-- Every frame, while somebody has a cord to throw.
function Grip.step(rules: Rope.Rules?)
	if rules then
		found = search(rules)
	else
		found, best, turn = nil, nil, 0
	end
end

function Grip.now(): Grip?
	return found
end

return Grip
