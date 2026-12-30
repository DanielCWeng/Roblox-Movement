--!strict
--[[
	Queen: thrown like a spear, she stays where she lands, and he can be there a moment later: behind whoever she hit, or at
	her side if she hit nobody. While she stands, his third button is "again" (Pieces.arrange), so he is free to do anything else.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")
local Pieces = require("./Pieces")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Standing = { At: CFrame, Victim: Fighter?, Arena: string, Until: number }

local FROM_WALL = 2.5 -- she may stick in one; he needs room beside her
local FLOOR_REACH = 60

local Queen = {}

local function flat(v: Vector3): Vector3
	local level = Vector3.new(v.X, 0, v.Z)
	return if level.Magnitude > 0.01 then level.Unit else -Vector3.zAxis
end

local function pickUp(fighter: Fighter)
	if fighter.Memory.Queen then
		fighter.Memory.Queen = nil
		Pieces.arrange(fighter)
	end
end

function Queen.throw(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Say("TheQueen")
	cast:Startup()
	cast:Shoot({
		From = cast:Muzzle(Vector3.new(0.8, 1.2, -2)),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Look = "TheQueenShot",
		Touched = function(victim, at)
			if Fighters.get(fighter.Id) ~= fighter or fighter.State.dead then
				return
			end
			local spot = at.Position - (if victim then Vector3.zero else flat(at.LookVector) * FROM_WALL)
			local floor = Ground.under(spot + Vector3.yAxis, FLOOR_REACH)
			if not floor then
				return
			end
			local standing: Standing = {
				At = CFrame.lookAt(floor, floor + flat(at.LookVector)),
				Victim = victim,
				Arena = fighter.Arena,
				Until = Fighters.time(fighter) + params.StaysSeconds,
			}
			fighter.Memory.Queen = standing
			Pieces.arrange(fighter)
			cast:Show("TheQueenStands", {
				At = standing.At,
				Victim = if victim then victim.Id else nil,
				Seconds = params.StaysSeconds,
			})
		end,
	})
	cast:Recover()
end

local function isStanding(fighter: Fighter): boolean
	local queen: Standing? = fighter.Memory.Queen
	return queen ~= nil and queen.Arena == fighter.Arena and Fighters.time(fighter) < queen.Until
end

function Queen.canFollow(fighter: Fighter): (boolean, string?)
	return isStanding(fighter), "NotNow"
end

-- Before the first frame: the move is about whoever she hit, wherever he happens to look.
function Queen.prepare(fighter: Fighter, cast: Cast)
	local queen: Standing? = fighter.Memory.Queen
	local victim = queen and queen.Victim
	cast.Target = if victim and Fighters.canHurt(fighter, victim) then victim else nil
end

-- Behind them, but never on the other side of a wall.
local function behind(victim: Fighter, studs: number): CFrame
	local feet = Fighters.feet(victim)
	local back = -flat(victim.Root.CFrame.LookVector)
	while studs > 1 and not Hitbox.clear(victim.Root.Position, victim.Root.Position + back * (studs + 1)) do
		studs -= 1
	end
	local spot = feet.Position + back * studs
	return CFrame.lookAt(spot, spot - back)
end

function Queen.follow(cast: Cast)
	local fighter = cast.Fighter
	local queen: Standing = fighter.Memory.Queen
	pickUp(fighter)
	cast:Wait(cast.Params.BlinkAt)
	local victim = cast.Target
	local to = if victim and Fighters.canHurt(fighter, victim) then behind(victim, cast.Params.Behind) else queen.At
	cast:Show("QueenFollowed", { From = Fighters.feet(fighter), To = to })
	Fighters.place(fighter, to)
	cast:Startup()
	cast:Sweep(cast.Move.Active)
	cast:Recover()
end

function Queen.step(fighter: Fighter)
	if fighter.Memory.Queen and not isStanding(fighter) then
		pickUp(fighter)
	end
end

Queen.pickUp = pickUp

return Queen
