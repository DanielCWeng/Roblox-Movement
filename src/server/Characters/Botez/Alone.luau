--!strict
--[[
	Alone: what the one who isn't steered does by herself while both are out. One plain blow at a time, always with the same
	wind-up, never two in a row: the little one punches, the big one kicks or throws a card from farther away.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Lives = require("./Lives")
local Minions = require("../../Fight/Minions")
local Out = require("./Out")
local Projectiles = require("../../Fight/Projectiles")
local Sister = require("./Sister")

type Fighter = FightTypes.Fighter
type Minion = Minions.Minion
type Act = { Kind: string, At: number, Victim: Fighter }

local AWAKENING: any = Characters.get("Botez").Awakening.Params
local RULES = AWAKENING.Alone
local MOVE_ID = "SisterHit"
local MOVE =
	{ Name = "Sister", Kind = "Shot", Family = "Projectile", Startup = 0, Active = 1, Recovery = 0, Hit = RULES.Hit }
local STANDS_OFF = 5 -- studs from them, a little nearer than when she only waits
local HAND = Vector3.new(0, 3.4, 0)
local CARD_RANGE = 60

local Alone = {}

local casts = 0

local function away(sister: Minion, victim: Fighter): number
	local way = victim.Root.Position - sister.At.Position
	return Vector3.new(way.X, 0, way.Z).Magnitude
end

local function throwCard(sister: Minion, victim: Fighter)
	casts += 1
	local owner, from = sister.Owner, sister.At.Position + HAND
	-- A shot belongs to a cast. This one is nobody's move, so it gets one that only knows what a shot asks for.
	local cast: any = {
		Id = -2e6 - casts,
		Fighter = owner,
		MoveId = MOVE_ID,
		Move = MOVE,
		Params = {},
		Landed = {},
		Aim = owner.Aim,
	}
	Projectiles.shoot(cast, {
		From = CFrame.lookAt(from, victim.Root.Position),
		Speed = RULES.CardSpeed,
		Range = CARD_RANGE,
		Radius = 1,
		Hit = RULES.Hit,
		Look = "Card",
	})
end

local function finish(sister: Minion, act: Act)
	local owner, victim = sister.Owner, act.Victim
	if act.Kind == "Card" then
		throwCard(sister, victim)
	elseif Fighters.canHurt(owner, victim) and away(sister, victim) <= RULES.Reach then
		if Sister.deal(sister, victim, RULES.Hit, { MoveId = MOVE_ID }) == "Parried" then
			sister.Memory.StaggerUntil = Fighters.time(owner) + AWAKENING.StaggerFrames / 60
			sister:Say("SisterHurt", { Damage = 0 })
		end
	end
end

local function choose(sister: Minion, victim: Fighter): string?
	local studs = away(sister, victim)
	if studs <= RULES.Reach - 1 then
		return if Out.resting(sister.Owner) == "Younger" then "Punch" else "Kick"
	elseif Out.resting(sister.Owner) == "Elder" and studs >= RULES.ThrowsFrom then
		return "Card"
	end
	return nil
end

-- True: she is busy and stays where she is.
function Alone.think(sister: Minion, dt: number): boolean
	local owner, memory = sister.Owner, sister.Memory
	local now = Fighters.time(owner)
	if Lives.isSisterDown(owner) or now < (memory.StaggerUntil or 0) or now < (memory.BusyUntil or 0) then
		return true
	end
	local act: Act? = memory.Act
	if act then
		if now >= act.At then
			memory.Act, memory.RestsUntil = nil, now + RULES.EverySeconds
			finish(sister, act)
		end
		return true
	end
	Sister.follow(sister, dt, STANDS_OFF)
	local victim: Fighter? = memory.Enemy
	memory.RestsUntil = memory.RestsUntil or now + RULES.EverySeconds
	if
		victim
		and now >= memory.RestsUntil
		and Fighters.canHurt(owner, victim)
		and away(sister, victim) <= RULES.Sees
	then
		local kind = choose(sister, victim)
		if kind then
			memory.Act = { Kind = kind, At = now + RULES.WindUpFrames / 60, Victim = victim } :: Act
			Sister.stand(sister, sister.At.Position, victim.Root.Position - sister.At.Position)
			sister:Say("SisterWindsUp", { Move = kind, Frames = RULES.WindUpFrames, Victim = victim.Id })
		end
	end
	return true
end

return Alone
