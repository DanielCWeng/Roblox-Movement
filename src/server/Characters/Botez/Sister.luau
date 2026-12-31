--!strict
--[[
	Sister: the second body. While one of them fights, the other one waits on the far side of whoever that is, so a clap brings
	her in from behind; nobody can touch her there. Awakened she fights along (Alone) and can be hit (Lives).
	A minion of the kit (Fight/Minions) moves her; clients draw whichever of the two is not the fighter's body.
]]

local Across = require("@game/ReplicatedStorage/Shared/Core/Across")
local Awakenings = require("../../Fight/Awakenings")
local Blinks = require("../../Body/Blinks")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")
local Hits = require("../../Fight/Hits")
local Minions = require("../../Fight/Minions")
local Scenes = require("../../Fight/Scenes")

type Fighter = FightTypes.Fighter
type Minion = Minions.Minion

local RULES: any = (Characters.get("Botez").Passive.Params :: any).Sister
local CHEST = Vector3.new(0, 3, 0)
local LOOK_EVERY = 0.1 -- seconds between two looks for a better place
local TRY_AGAIN = 1 -- when the server is full of minions
local STAYS = 1e6 -- seconds: as long as her sister
-- Every minion can be struck. While she rests her middle is this far under the table, where nothing gets to.
local OUT_OF_REACH = -4000
local BODY = { Radius = 1.6, Height = 5.4 }

local Sister = {
	-- Set by the kit: what she does while both are out, and what happens when somebody hits her then.
	Fights = nil :: ((Minion, dt: number) -> boolean)?,
	Hurt = nil :: ((Minion, by: Fighter, amount: number) -> ())?,
}

local striking: Minion? = nil
local parried = false

function Sister.of(fighter: Fighter): Minion?
	local sister = fighter.Memory.Sister
	return if sister and table.find(Minions.of(fighter), sister) then sister else nil
end

local function level(v: Vector3, otherwise: Vector3): Vector3
	local flat = Vector3.new(v.X, 0, v.Z)
	return if flat.Magnitude > 0.05 then flat.Unit else otherwise
end

-- The nearest enemy who is worth going round.
function Sister.enemy(fighter: Fighter, within: number?): Fighter?
	for _, other in Fighters.near(fighter.Arena, fighter.Root.Position, within or RULES.Sees) do
		if Fighters.canHurt(fighter, other) then
			return other
		end
	end
	return nil
end

function Sister.stand(sister: Minion, at: Vector3, look: Vector3)
	sister.At = CFrame.lookAlong(at, level(look, sister.At.LookVector))
end

------------------------------------------------------------------------------------------------
-- Where she waits
------------------------------------------------------------------------------------------------

local function flat(v: Vector3): { number }
	return { v.X, v.Z }
end

-- Behind the enemy, else beside her sister, else close to her: never on the other side of a wall.
local function place(owner: Fighter, enemy: Fighter?, across: number?): Vector3
	-- Her sister jumps and flies; she stays on the floor below.
	local feet = Ground.under(owner.Root.Position) or Fighters.feet(owner).Position
	local look = owner.Root.CFrame.LookVector
	local rules = if across then { Across = across, Beside = RULES.Beside, Behind = RULES.Behind } else RULES
	for _, about in { enemy or false, false } :: { any } do
		local spot = Across.spot(flat(feet), flat(look), about and flat(about.Root.Position), rules)
		local at = Blinks.settle(Vector3.new(spot[1], feet.Y, spot[2]))
		local from = if about then about.Root.Position else owner.Root.Position
		if Hitbox.clear(from, at + CHEST) and Ground.under(at + CHEST, 12) then
			return at
		end
	end
	return feet
end

-- One step towards her place. across: how far behind them, if not as usual.
function Sister.follow(sister: Minion, dt: number, across: number?)
	local memory, owner = sister.Memory, sister.Owner
	memory.LookIn = (memory.LookIn or 0) - dt
	if memory.LookIn <= 0 then
		memory.LookIn = LOOK_EVERY
		memory.Enemy = Sister.enemy(owner)
		memory.Goal = place(owner, memory.Enemy, across)
	end
	local at, goal: Vector3 = sister.At.Position, memory.Goal
	local next = Across.step(flat(at), flat(goal), RULES.Speed * dt, RULES.Leash)
	local enemy: Fighter? = memory.Enemy
	local toward = if enemy then enemy.Root.Position - at else owner.Root.CFrame.LookVector
	Sister.stand(sister, Vector3.new(next[1], at.Y + (goal.Y - at.Y) * math.min(1, dt * 12), next[2]), toward)
end

------------------------------------------------------------------------------------------------
-- Changing places
------------------------------------------------------------------------------------------------

-- The fighter stands where she stood, she where the fighter was. In the air they change in the air. False: there was no room.
function Sister.trade(fighter: Fighter, sister: Minion): boolean
	local feet, enemy = Fighters.feet(fighter), Sister.enemy(fighter)
	local toward = if enemy then enemy.Root.Position else (feet * CFrame.new(0, 0, -30)).Position
	local from = if enemy then enemy.Root.Position else fighter.Root.Position
	local spot = sister.At.Position
	local moved = false
	if Ground.isAirborne(fighter) then
		local floor = Ground.under(fighter.Root.Position)
		local up = Vector3.new(spot.X, if floor then spot.Y + feet.Y - floor.Y else feet.Y, spot.Z)
		if Hitbox.clear(from, up + CHEST) then
			Fighters.place(fighter, CFrame.lookAt(up, Vector3.new(toward.X, up.Y, toward.Z)))
			moved = true
		end
	else
		moved = Blinks.to(fighter, spot, toward, from)
	end
	if moved then
		Sister.stand(sister, Blinks.settle(feet.Position), toward - feet.Position)
		sister.Memory.LookIn = 0
	end
	return moved
end

-- The fighter has changed places with the enemy: she comes out behind them again, not in the middle of the picture.
function Sister.comeAlong(fighter: Fighter, sister: Minion, enemy: Fighter)
	local at = place(fighter, enemy)
	Sister.stand(sister, at, enemy.Root.Position - at)
	sister.Memory.Goal, sister.Memory.LookIn = at, 0
end

------------------------------------------------------------------------------------------------
-- Hitting for the fighter
------------------------------------------------------------------------------------------------

-- A blow of hers. A parry is her bad luck: the one who is steered doesn't even stagger.
function Sister.deal(
	sister: Minion,
	victim: Fighter,
	hit: any,
	options: { MoveId: string, Cast: FightTypes.Cast? }
): string
	striking, parried = sister, false
	local outcome = Hits.deal(sister.Owner, victim, hit, {
		MoveId = options.MoveId,
		Cast = options.Cast,
		Family = "Summon",
		From = sister.At.Position + CHEST,
	})
	striking = nil
	return if parried then "Parried" else outcome
end

function Sister.isStriking(fighter: Fighter): boolean
	return striking ~= nil and striking.Owner == fighter
end

-- From the kit's BeforeHit.
function Sister.judge(blow: FightTypes.Blow)
	if striking and blow.Attacker == striking.Owner and blow.Outcome == "Parried" then
		parried = true
		blow.Outcome = "Dodged"
	end
end

------------------------------------------------------------------------------------------------
-- Being there
------------------------------------------------------------------------------------------------

local function think(sister: Minion, dt: number)
	local memory, owner = sister.Memory, sister.Owner
	if owner.Arena ~= memory.Arena then
		memory.Arena = owner.Arena
		Sister.stand(sister, place(owner, nil), owner.Root.CFrame.LookVector)
	elseif memory.Flying or Scenes.isLocked(owner) then
		return
	elseif not (memory.Fights and Sister.Fights and Sister.Fights(sister, dt)) then
		Sister.follow(sister, dt)
	end
end

local function add(fighter: Fighter, fights: boolean, at: CFrame)
	local sister = Minions.add(fighter, {
		Look = if fights then "SisterFights" else "SisterRests",
		At = at,
		Health = 1,
		Radius = if fights then BODY.Radius else 0,
		Height = if fights then BODY.Height else OUT_OF_REACH * 2,
		Seconds = STAYS,
		Think = think,
		Hurt = function(sister, by, amount)
			if fights and Sister.Hurt then
				Sister.Hurt(sister, by, amount)
			end
		end,
	})
	fighter.Memory.Sister = sister
	if sister then
		sister.Memory.Arena, sister.Memory.Fights = fighter.Arena, fights
	end
end

-- Every step: she is there, and as the one she has to be.
function Sister.step(fighter: Fighter)
	local fights = Awakenings.isAwake(fighter)
	local sister = Sister.of(fighter)
	if sister and sister.Memory.Fights == fights then
		return
	end
	local now, tried = Fighters.time(fighter), fighter.Memory.SisterTried
	if not sister and tried and now - tried < TRY_AGAIN then
		return
	end
	fighter.Memory.SisterTried = now
	local at = if sister then sister.At else CFrame.new(place(fighter, nil)) * fighter.Root.CFrame.Rotation
	if sister then
		sister:Remove("Changed")
	end
	add(fighter, fights, at)
end

return Sister
