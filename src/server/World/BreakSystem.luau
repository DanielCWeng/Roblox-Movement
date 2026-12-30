--!strict
--[[
	BreakSystem: bodies against the map. Owner: MAP. Who is thrown into something breakable goes through it, who is thrown
	into a wall leaves a crack, and a dash goes through what is flimsy. What skills break comes in through Place.breakAt.
]]

local RunService = game:GetService("RunService")

local Breaks = require("./Breaks")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Hits = require("../Fight/Hits")
local Tell = require("../Fight/Tell")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local WallHits = require("../Body/WallHits")

type Fighter = FightTypes.Fighter

local WALL = Config.Place.WallHit
local DASH = Config.Place.DashThrough
local FPS = Config.Feel.FPS
local THROWN = 1 -- the power of a body in flight
local PUNCH = { Reach = 3, Radius = 2 } -- studs: how far in front a fist breaks things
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

local function hitWall(hit: WallHits.WallHit)
	local thing = Breaks.of(hit.Part)
	if thing and thing.Strength <= THROWN and not thing.Alone then
		Breaks.smash({ thing }, hit.At + hit.Normal * 3, 1, hit.Victim)
		Hits.hurt(hit.Victim, WALL.ThroughDamage, "Wall", true)
		return
	end
	Net.tell("World", Tell.audience(hit.Victim), {
		Kind = "Wall",
		At = CFrame.lookAlong(hit.At, hit.Normal),
		Power = if hit.Speed > 60 then 2 else 1,
	})
	stayDown(hit.Victim)
	Hits.hurt(hit.Victim, WALL.Damage, "Wall", true)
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
	Needs = { "PlaceSystem" },
	start = function()
		Breaks.gather()
		WallHits.Hit:Connect(hitWall)
		Events.MoveStarted:Connect(punched)
		local turn = 0
		RunService.Heartbeat:Connect(function()
			turn += 1
			if turn % 4 == 0 then
				local now = os.clock()
				for _, fighter in Fighters.all() do
					runThrough(fighter, now)
				end
			elseif turn % 4 == 2 then
				Breaks.step()
			end
		end)
	end,
}
