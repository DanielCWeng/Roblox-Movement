--!strict
--[[
	BreakSystem: bodies against the map. Owner: MAP. Who is thrown into something breakable goes through it, who is thrown
	into a wall goes through it when the throw is hard or the wall cracked, or else leaves a crack; a dash goes through what
	is flimsy. What skills break comes in through Place.
]]

local RunService = game:GetService("RunService")

local Bites = require("./Bites")
local Breaks = require("./Breaks")
local Collapse = require("./Collapse")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Craters = require("./Craters")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local Tell = require("../Fight/Tell")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Panels = require("@game/ReplicatedStorage/Shared/Core/Panels")
local Walls = require("./Walls")
local WallHits = require("../Body/WallHits")

type Fighter = FightTypes.Fighter

local WALL = Config.Place.WallHit
local DASH = Config.Place.DashThrough
local FPS = Config.Feel.FPS
local THROWN = 1 -- the power of a body in flight against a thing
local PUNCH = Config.Place.PunchThrough
local LONGEST = 0.25 -- seconds between two looks that still tell a speed

local last: { [Fighter]: { At: Vector3, Clock: number } } = setmetatable({}, { __mode = "k" }) :: any

local function stayDown(victim: Fighter)
	local state = victim.State
	if state.dead or not FighterState.isRagdolled(state, Fighters.time(victim)) then
		return
	end
	local more = WALL.ExtraDownFrames / FPS
	state.ragdollUntil += more
	state.getUpUntil += more
	state.stunUntil = math.max(state.stunUntil, state.getUpUntil)
	for _, window in state.iframes do
		if window.Source == "WakeUp" then
			window.From += more
			window.To += more
		end
	end
end

local function hurt(hit: WallHits.WallHit, damage: number)
	if hit.First then
		Hits.hurt(hit.Victim, damage, "Wall", true)
	end
end

local function hitWall(hit: WallHits.WallHit)
	local from = hit.At - hit.Way * 3
	local thing = Breaks.of(hit.Part)
	if thing and Breaks.yields(thing, THROWN) then
		Breaks.smash({ thing }, from, 1, hit.Victim)
		hurt(hit, WALL.ThroughDamage)
		return
	end
	local wall = Walls.of(hit.Part)
	if hit.Through then
		-- One more than it takes: whatever stands beside the way would catch a shoulder.
		if wall and Walls.isStanding(wall) then
			Breaks.strike(Bites.body(hit), from, wall.Strength, hit.Victim)
		end
		hurt(hit, WALL.ThroughDamage)
		return
	end
	if wall then
		Breaks.strike(Bites.body(hit), from, Bites.forceOf(hit), hit.Victim)
	end
	Net.tell("World", Tell.audience(hit.Victim), {
		Kind = "Wall",
		At = CFrame.lookAlong(hit.At, hit.Normal),
		Power = if hit.Speed > 60 then 2 else 1,
	})
	if hit.First then
		stayDown(hit.Victim)
	end
	hurt(hit, WALL.Damage)
end

-- The victim's own client hears where it will go through before it gets there: its body arrives sooner than the message
-- that the wall is broken.
local function foresee(victim: Fighter, hits: { WallHits.WallHit })
	if not victim.Player then
		return
	end
	local list: { any } = {}
	for _, hit in hits do
		local through: { Walls.Struck } = if Breaks.of(hit.Part) then {} else Bites.body(hit)
		for _, struck in through do
			local set: Panels.Set = {}
			for _, panel in struck.Panels do
				set[panel] = true
			end
			table.insert(list, struck.Wall.Id)
			table.insert(list, Panels.write(set))
		end
	end
	if #list > 0 then
		Net.tell("World", { victim.Player }, { Kind = "Ahead", Walls = list })
	end
end

-- The player's own client has already gone through (client/World/BreakSystem); here we only see somebody who is fast.
local function runThrough(fighter: Fighter, now: number)
	local at = fighter.Root.Position
	local before = last[fighter]
	last[fighter] = { At = at, Clock = now }
	if not before or now - before.Clock > LONGEST or fighter.Arena ~= "Town" then
		return
	end
	local way = (at - before.At) * Vector3.new(1, 0, 1)
	if way.Magnitude / math.max(now - before.Clock, 1 / 240) < DASH.Speed then
		return
	end
	local found = Breaks.near(at + way.Unit, DASH.Reach, 0)
	if #found > 0 then
		Breaks.smash(found, at - way.Unit * 2, 1, fighter)
	end
end

-- Small things don't need a skill: a punch is enough. Skills come in through Place.breakAt.
local function punched(cast: FightTypes.Cast)
	local fighter = cast.Fighter
	if MoveClass.of(cast.MoveId) ~= "M1" or fighter.Arena ~= "Town" then
		return
	end
	task.wait(cast.Move.Startup / FPS)
	local at = fighter.Root.Position
	local look = fighter.Root.CFrame.LookVector
	if fighter.Cast == cast then
		Breaks.smash(Breaks.near(at + look * PUNCH.Reach, PUNCH.Radius, 0), at, 1, fighter)
	end
end

return {
	Needs = { "PlaceSystem", "FightSystem" },
	start = function()
		Breaks.gather()
		Collapse.gather()
		Craters.start()
		WallHits.GivesWay = Bites.givesWay
		WallHits.Hit:Connect(hitWall)
		WallHits.Foreseen:Connect(foresee)
		WallHits.Slammed:Connect(function(victim)
			Craters.add(victim.Root.Position, 1)
		end)
		Events.Awakened:Connect(function(fighter)
			Craters.add(fighter.Root.Position, 2)
		end)
		Events.MoveStarted:Connect(punched)
		local turn = 0
		RunService.Heartbeat:Connect(function()
			turn += 1
			local now = os.clock()
			if turn % 4 == 0 then
				for _, fighter in Fighters.all() do
					runThrough(fighter, now)
				end
			elseif turn % 4 == 2 then
				Collapse.step(now)
				Craters.step(now)
				Breaks.step(Collapse.mayGrow)
			end
			Breaks.flush()
		end)
	end,
}
