--!strict
--[[
	KingOrders: the four skills of the awakening. He only points; the Big King does the work, and goes on with it even if he is
	knocked down a moment later.
]]

local Aiming = require("./Aiming")
local BigKing = require("./BigKing")
local Blasts = require("./Blasts")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Minions = require("../../Fight/Minions")
local Push = require("../../Body/Push")
local Summons = require("./Summons")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Minion = Minions.Minion

local SWEEP_HEIGHT = Vector3.new(0, 1, 0)

local KingOrders = {}

-- For CanStart: his helper has to be there and near enough.
function KingOrders.refusal(fighter: Fighter, moveId: string): string?
	local move = fighter.Character.Moves[moveId]
	local within = move and move.Params and move.Params.NeedsKingWithin
	if not within then
		return nil
	end
	local king = BigKing.of(fighter)
	local near = king and (king.At.Position - fighter.Root.Position).Magnitude <= within
	return if near then nil else "NotNow"
end

local function kingOf(cast: Cast): Minion
	local king = BigKing.of(cast.Fighter)
	if not king then
		cast:Finish()
	end
	return king :: Minion
end

------------------------------------------------------------------------------------------------
-- Stomp and sweep
------------------------------------------------------------------------------------------------

local function stomp(cast: Cast)
	local params = cast.Params
	cast:Wait(params.OrderAt)
	local king = kingOf(cast)
	local to = Aiming.spot(cast, params.Range, king.At.Position)
	local studs = (to - king.At.Position).Magnitude
	local frames = cast.Move.Startup - params.OrderAt + math.max(0, studs - params.NearStuds) * params.FramesPerStud
	king.Memory.Prey = cast.Target
	cast:Show("KingShadow", { At = CFrame.new(to), Frames = frames })
	BigKing.hop(king, to, frames, params.HopHeight, function()
		cast:Show("KingLands", { At = CFrame.new(to) })
		Blasts.now(cast, to, cast.Move.Hit :: any)
		BigKing.treadOnOwner(king)
	end)
	cast:Recover()
end

local function sweepOnce(cast: Cast, king: Minion, already: { [any]: boolean })
	local hit = cast.Move.Hit :: any
	local at = king.At + SWEEP_HEIGHT
	for _, victim in Hitbox.find(cast.Fighter, hit.Shape, at, true) do
		if not already[victim] then
			already[victim] = true
			Summons.deal(cast, victim, hit, king.At.Position)
		end
	end
	for _, thing in Hitbox.things(cast.Fighter, hit.Shape, at) do
		if not already[thing] then
			already[thing] = true
			thing.Struck(cast.Fighter, hit.Damage, thing.At.Position)
		end
	end
end

local function sweep(cast: Cast)
	local params, move = cast.Params, cast.Move
	cast:Wait(params.OrderAt)
	local king = kingOf(cast)
	local fighter = cast.Fighter
	local to = Aiming.spot(cast, params.Range, king.At.Position)
	local way = to - king.At.Position
	local studs = math.clamp(Vector3.new(way.X, 0, way.Z).Magnitude - params.StandsOff, 0, params.StepStuds)
	local look = Aiming.flat(way, king.At.LookVector)
	local windUp = move.Startup - params.OrderAt
	king.Memory.Prey = cast.Target
	king.Memory.Busy = Fighters.time(fighter) + (windUp + move.Active + params.PutsBackFrames) / 60
	BigKing.hop(king, Aiming.floor(king.At.Position + look * studs, king.At.Position.Y), params.StepFrames, 1.5)
	king:Say("KingSweep", { Look = look, Frames = windUp, Active = move.Active, After = params.PutsBackFrames })
	cast:Startup()
	-- From here on the cross is moving, whatever becomes of him.
	local already = {}
	for _ = 1, move.Active do
		sweepOnce(cast, king, already)
		cast:Wait(1)
	end
	cast:Recover()
end

function KingOrders.order(cast: Cast)
	if cast.MoveId == "BigStomp" then
		stomp(cast)
	else
		sweep(cast)
	end
end

------------------------------------------------------------------------------------------------
-- Throw Me! and Castling
------------------------------------------------------------------------------------------------

local function arcHeight(frames: number): number
	local seconds = frames / 60
	return workspace.Gravity * seconds * seconds / 8
end

-- Close enough to somebody to go off, or already at the end of the flight.
local function flight(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	for _ = 1, cast.Move.Active do
		if Aiming.nearest(fighter, fighter.Root.Position, params.BumpWithin) then
			return
		end
		cast:Wait(1)
	end
end

function KingOrders.throwMe(cast: Cast)
	local fighter, params, move = cast.Fighter, cast.Params, cast.Move
	local king = kingOf(cast)
	local feet = Fighters.feet(fighter)
	-- The giant comes to him and bends down.
	local beside = Aiming.floor((feet * CFrame.new(params.HandStuds, 0, 1)).Position, feet.Position.Y)
	BigKing.hop(king, beside, params.PickAt, 2)
	king.Memory.Busy = Fighters.time(fighter) + (move.Startup + 20) / 60
	king:Say("KingPicksUp", { Frames = params.PickAt, Throw = move.Startup, Look = cast:Here().LookVector })
	cast:Wait(params.PickAt)
	-- Up on an arc whose highest point, in the hand, comes exactly when he is thrown.
	local up = move.Startup - params.PickAt
	local toHand = king.At.Position - Fighters.feet(fighter).Position
	Push.launch(fighter, Aiming.flat(toHand), { Distance = params.HandStuds, Height = arcHeight(up * 2) }, 0)
	cast:Startup()
	local from = Fighters.feet(fighter).Position
	local to = Aiming.spot(cast, params.Range)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	cast:Show("ThrowMeGo", { At = CFrame.new(to), Frames = move.Active })
	Push.launch(fighter, Aiming.flat(way), {
		Distance = way.Magnitude,
		Height = params.ThrowHeight,
	}, 0)
	flight(cast)
	Push.stop(fighter)
	cast:Show("ThrowMeLands", { At = Fighters.feet(fighter) })
	cast:Strike()
	cast:Wait(move.Recovery)
end

function KingOrders.castling(cast: Cast)
	cast:Startup()
	local fighter, king = cast.Fighter, kingOf(cast)
	local mine, his = Fighters.feet(fighter), king.At
	local look = fighter.Aim.Look
	king.Memory.Hop = nil
	king.At = CFrame.lookAlong(Aiming.floor(mine.Position, mine.Position.Y), his.LookVector)
	Fighters.place(fighter, CFrame.lookAlong(his.Position, Aiming.flat(look)))
	cast:Show("CastlingDone", { From = mine, To = his })
	king:Say("KingCastled")
	cast:Recover()
end

return KingOrders
