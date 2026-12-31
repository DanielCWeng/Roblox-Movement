--!strict
--[[
	ThreeAhead: three lights over somebody. Every punch, dash, skill and block of theirs puts one out; with the third one the square
	under them closes, a moment later. Whoever does nothing for long enough has answered it. The lights stay when his cast is over.
]]

local Delayed = require("../../Fight/Delayed")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Tell = require("../../Fight/Tell")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter
type Mark = { Cast: Cast, Left: number, Until: number, CountsFrom: number, Arena: string }

local CHEST = Vector3.new(0, 3, 0)

local ThreeAhead = {}

-- By victim, then by whose lights they are.
local marks: { [Fighter]: { [Fighter]: Mark } } = setmetatable({}, { __mode = "k" }) :: any

local function show(owner: Fighter, cue: string, data: { [string]: any })
	Tell.near(owner, { Kind = "Show", Fighter = owner.Id, Cast = 0, Cue = cue, Data = data })
end

local function take(victim: Fighter, owner: Fighter, how: string)
	local own = marks[victim]
	if own and own[owner] then
		own[owner] = nil
		show(owner, "LightsOver", { Victim = victim.Id, How = how })
	end
end

local function lay(cast: Cast, victim: Fighter)
	local params, owner = cast.Params, cast.Fighter
	local own = marks[victim] or {}
	marks[victim] = own
	local now = Fighters.time(owner)
	own[owner] =
		{ Cast = cast, Left = params.Lights, Until = now + params.Seconds, CountsFrom = now, Arena = owner.Arena }
	cast:Show("LightsOn", { Victim = victim.Id, Lights = params.Lights, Seconds = params.Seconds })
end

-- Whom it is for: the one in his sights, and with more than one allowed whoever else is about there.
local function chosen(cast: Cast): { Fighter }
	local params, fighter = cast.Params, cast.Fighter
	local found: { Fighter } = {}
	local target = cast.Target
	if target and not target.State.dead then
		table.insert(found, target)
	end
	local look = cast:Here().LookVector
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, params.Range) do
		if #found >= params.MaxTargets then
			break
		end
		local way = other.Root.Position - fighter.Root.Position
		way = Vector3.new(way.X, 0, way.Z)
		if other ~= target and Fighters.canHurt(fighter, other) and way.Magnitude > 0.1 then
			if math.deg(look:Angle(way)) <= params.AimDegrees then
				table.insert(found, other)
			end
		end
	end
	return found
end

function ThreeAhead.run(cast: Cast)
	cast:Startup()
	for _, victim in chosen(cast) do
		lay(cast, victim)
	end
	cast:Recover()
end

local function close(mark: Mark, victim: Fighter, owner: Fighter)
	local cast = mark.Cast
	local move = cast.Move
	local spot = Fighters.feet(victim).Position
	local hit = move.Hit :: any
	show(owner, "SquareCloses", {
		At = spot,
		Frames = cast.Params.WarnFrames,
		Radius = hit.Shape.Radius,
		Victim = victim.Id,
	})
	Delayed.strike(cast, CFrame.new(spot + CHEST), hit, cast.Params.WarnFrames, function(struck)
		if #struck > 0 then
			Events.Deed:Fire(owner, "ThirdLight", 1)
			Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "ThreeClosed" })
		end
	end)
end

Events.Acted:Connect(function(victim, what)
	local own = marks[victim]
	if not own or what == "Escape" then
		return -- getting out of a knockdown isn't a move of theirs
	end
	for owner, mark in table.clone(own) do
		local now = Fighters.time(owner)
		if now >= mark.CountsFrom then
			mark.Left -= 1
			mark.CountsFrom = now + mark.Cast.Params.BetweenFrames / 60
			show(owner, "LightOut", { Victim = victim.Id, Left = mark.Left })
			if mark.Left <= 0 then
				own[owner] = nil
				close(mark, victim, owner)
			end
		end
	end
end)

-- Every step of his: lights that nobody has put out, and those whose bearer is gone.
function ThreeAhead.step(owner: Fighter)
	for victim, own in marks do
		local mark = own[owner]
		if not mark then
			continue
		elseif victim.State.dead or Fighters.get(victim.Id) ~= victim or victim.Arena ~= owner.Arena then
			take(victim, owner, "Gone")
		elseif Fighters.time(owner) >= mark.Until then
			take(victim, owner, "Waited")
			Tell.near(owner, { Kind = "Say", Fighter = owner.Id, Line = "ThreeWaited" })
		end
	end
end

-- He is out of the fight, and what he had seen with him.
local function forget(fighter: Fighter)
	for victim in marks do
		take(victim, fighter, "Gone")
	end
	marks[fighter] = nil
end

Events.KnockedOut:Connect(forget)
Events.FighterRemoved:Connect(forget)

return ThreeAhead
