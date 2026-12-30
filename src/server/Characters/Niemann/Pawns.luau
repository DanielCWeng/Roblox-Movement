--!strict
--[[
	Pawns: Flicked Pawn and, awakened, Rapid Fire. They fly straight and bounce off walls, and off his own standing boards,
	because those are solid. Every bounce on the way adds damage; close to his thumb the single one knocks down instead.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast

-- Carried in the numbers of the hit, so that a blow knows which pawn it came from.
type Way = { By: FightTypes.Fighter, FlownAt: number, Speed: number, Bounces: { number }, Params: { [string]: any } }

local Pawns = {}

local walls = RaycastParams.new()
walls.FilterType = Enum.RaycastFilterType.Exclude
walls.RespectCanCollide = true

-- After how many studs it will bounce. Walls don't move, so this can be known at the flick.
local function bounces(from: CFrame, range: number, most: number): { number }
	walls.FilterDescendantsInstances = { workspace:FindFirstChild("Fighters") :: any }
	local found: { number } = {}
	local at, way, flown = from.Position, from.LookVector, 0
	while #found < most and flown < range do
		local hit = workspace:Raycast(at, way * (range - flown), walls)
		if not hit then
			break
		end
		flown += (hit.Position - at).Magnitude
		table.insert(found, flown)
		way -= 2 * way:Dot(hit.Normal) * hit.Normal
		at = hit.Position + hit.Normal * 0.05
	end
	return found
end

local function flick(cast: Cast, degrees: number)
	local params = cast.Params
	local fighter = cast.Fighter
	local from = cast:Muzzle(Vector3.new(0.6, 0.9, -1.8))
	from = CFrame.lookAlong(
		from.Position,
		CFrame.fromAxisAngle(Vector3.yAxis, math.rad(degrees)):VectorToWorldSpace(from.LookVector)
	)
	local hit: any = table.clone(cast.Move.Hit :: any)
	local way: Way = {
		By = fighter,
		FlownAt = Fighters.time(fighter),
		Speed = params.Speed,
		Bounces = bounces(from, params.Range, params.Bounces),
		Params = params,
	}
	hit.Way = way
	cast:Shoot({
		From = from,
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Bounces = params.Bounces,
		Hit = hit,
		Look = "FlickedPawnShot",
	})
end

function Pawns.flick(cast: Cast)
	local params, count = cast.Params, cast.Params.Pawns or 1
	cast:Startup()
	for i = 1, count do
		-- A fan: from the middle outwards, so that the first one goes where he aims.
		local side = if i % 2 == 0 then 1 else -1
		local step = math.floor(i / 2)
		flick(cast, side * step * (params.SpreadDegrees or 0) / math.max(1, count - 1))
		if i < count then
			cast:Wait(cast.Move.Every or 1)
		end
	end
	cast:Recover()
end

function Pawns.beforeHit(fighter: FightTypes.Fighter, blow: FightTypes.Blow)
	local way: Way? = (blow.Hit :: any).Way
	-- Sent back by somebody it is an ordinary pawn.
	if not way or blow.Attacker ~= fighter or way.By ~= fighter then
		return
	end
	local flown = (Fighters.time(fighter) - way.FlownAt) * way.Speed
	local count = 0
	for _, at in way.Bounces do
		count += if flown >= at then 1 else 0
	end
	if blow.Damage > 0 and blow.Outcome ~= "Blocked" then
		blow.Damage += count * way.Params.PerBounce
	end
	if count == 0 and way.Params.Close and flown <= way.Params.CloseRange and blow.Outcome == "Hit" then
		local close = way.Params.Close
		blow.Hit.Stun, blow.Hit.Push = nil, nil
		blow.Hit.Down, blow.Hit.Launch = close.Down, close.Launch
	end
end

return Pawns
