--!strict
--[[
	Dummies: wooden figures that do one thing, over and over, so that one can practise the answer to it.
	Numbers: Config.Practice.Dummy.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Driver = require("./Driver")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Health = require("../Fight/Health")

type Fighter = FightTypes.Fighter

export type Dummy = {
	Fighter: Fighter,
	Mode: string,
	Home: CFrame,
	Next: number, -- os.clock: when it does its thing again
	Side: number, -- 1 or -1: which way it dashes next, whether its jump has a second one
	HitAt: number, -- when it was last touched
	AwaySince: number?,
}

local RULES = Config.Practice.Dummy
local WALK = Config.Practice.Sparring

local Dummies = {}

local byFighter: { [Fighter]: Dummy } = setmetatable({}, { __mode = "k" }) :: any

Events.HitLanded:Connect(function(blow)
	local dummy = byFighter[blow.Victim]
	if dummy then
		dummy.HitAt = os.clock()
	end
end)

function Dummies.new(fighter: Fighter, mode: string, home: CFrame): Dummy
	local dummy: Dummy = {
		Fighter = fighter,
		Mode = mode,
		Home = home,
		Next = 0,
		Side = 1,
		HitAt = -math.huge,
		AwaySince = nil,
	}
	byFighter[fighter] = dummy
	return dummy
end

local function nearestPlayer(fighter: Fighter, range: number): Fighter?
	for _, near in Fighters.near(fighter.Arena, fighter.Root.Position, range) do
		if near.Player and not near.Safe then
			return near
		end
	end
	return nil
end

local does: { [string]: (Dummy, Fighter?, now: number) -> () } = {
	Stand = function() end,
	Block = function(dummy, _, now)
		-- Lets go for a moment now and then, or the guard would never recover.
		if now >= dummy.Next then
			dummy.Next = now + RULES.Block.RepressIntervalSeconds
		end
		Driver.hold(
			dummy.Fighter,
			"Block",
			dummy.Next - now < RULES.Block.RepressIntervalSeconds - RULES.Block.ReleaseSeconds
		)
	end,
	["Block after first hit"] = function(dummy, _, now)
		Driver.hold(dummy.Fighter, "Block", now - dummy.HitAt < RULES.GuardAfterHitSeconds)
	end,
	["Hit back"] = function(dummy, player, now)
		if player and now >= dummy.Next and Driver.isFree(dummy.Fighter) then
			if (player.Root.Position - dummy.Fighter.Root.Position).Magnitude <= RULES.HitBackRange then
				dummy.Next = now + RULES.HitBack.IntervalSeconds
				Driver.press(dummy.Fighter, "M1")
			end
		end
	end,
	Dash = function(dummy, player, now)
		if player and now >= dummy.Next and Driver.isFree(dummy.Fighter) then
			dummy.Next = now + RULES.Dash.IntervalSeconds
			dummy.Side = -dummy.Side
			local look = Driver.flat(dummy.Fighter.Aim.Look)
			Driver.dash(dummy.Fighter, Vector3.new(-look.Z, 0, look.X) * dummy.Side)
		end
	end,
	Throw = function(dummy, player, now)
		if player and now >= dummy.Next and Driver.isFree(dummy.Fighter) then
			dummy.Next = now + RULES.Throw.IntervalSeconds
			Driver.press(dummy.Fighter, "Skill1")
		end
	end,
	Jump = function(dummy, _, now)
		if now < dummy.Next then
			return
		elseif dummy.Side < 0 and Driver.jumpAgain(dummy.Fighter) then
			dummy.Side = 1
			dummy.Next = now + RULES.Jump.IntervalSeconds
		else
			dummy.Side = -dummy.Side
			dummy.Next = now + (if dummy.Side < 0 then RULES.Jump.AgainAfterSeconds else RULES.Jump.IntervalSeconds)
			Driver.jump(dummy.Fighter)
		end
	end,
}

function Dummies.setMode(dummy: Dummy, mode: string)
	assert(does[mode], `a dummy can't do {mode}`)
	Driver.hold(dummy.Fighter, "Block", false)
	dummy.Mode, dummy.Next = mode, os.clock() + 0.5
end

-- Back to its place, on foot; when something is in the way it is simply there again.
local function goHome(dummy: Dummy, now: number): boolean
	local fighter = dummy.Fighter
	if fighter.Cast or fighter.Guard.blocking or not Driver.isFree(fighter) or now - dummy.HitAt < 1 then
		Driver.walk(fighter, Vector3.zero)
		return false
	elseif Driver.home(fighter, dummy.Home, WALK.HomeToleranceStuds) then
		dummy.AwaySince = nil
		return true
	end
	dummy.AwaySince = dummy.AwaySince or now
	if now - (dummy.AwaySince :: number) > WALK.ReturnTimeoutSeconds then
		dummy.AwaySince = nil
		Fighters.place(fighter, dummy.Home)
	end
	return false
end

function Dummies.step(dummy: Dummy, dt: number)
	local fighter = dummy.Fighter
	if fighter.State.dead then
		return
	end
	local now = os.clock()
	local player = nearestPlayer(fighter, RULES.Throw.Range)
	if player then
		Driver.aim(fighter, player.Root.Position, player)
	else
		Driver.aim(fighter, (dummy.Home * CFrame.new(0, fighter.Root.Position.Y - dummy.Home.Y, -20)).Position)
	end
	-- The one that dashes may wander, but not out of its bay.
	local strayed = Driver.flat(fighter.Root.Position - dummy.Home.Position).Magnitude
	local isHome = (dummy.Mode == "Dash" and strayed < RULES.Dash.Room) or goHome(dummy, now)
	does[dummy.Mode](dummy, player, now)
	if isHome then
		Driver.watch(fighter, fighter.Aim.Point, dt)
	end
	local state = fighter.State
	if state.hp < state.maxHp and now - dummy.HitAt > RULES.AutoHealAfterSeconds then
		Health.heal(fighter, state.maxHp)
	end
end

return Dummies
