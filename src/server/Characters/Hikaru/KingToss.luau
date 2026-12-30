--!strict
--[[
	KingToss: by the collar, once round, and off to where the camera looks. Whoever they fly into is hurt as well.
	Nobody caught: he has a spare king in his pocket and throws that.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Grabs = require("../../Fight/Grabs")
local Hits = require("../../Fight/Hits")
local Puppets = require("../../Body/Puppets")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter
type Flight = { Body: Fighter, Until: number, Met: { [Fighter]: boolean }, Hit: any }

local SPARE_FRAMES = 12 -- of stun beyond the hold, so that letting go never lets them escape
local BODY_WIDE, BODY_HIGH = 4.5, 6.5 -- how near somebody has to be to be flown into

local KingToss = {}

local flying: { [Fighter]: Flight } = setmetatable({}, { __mode = "k" }) :: any -- by who threw

local function catchHit(hit: any, frames: number): any
	local catch = table.clone(hit)
	catch.Damage, catch.Down, catch.Launch = 0, nil, nil
	catch.Stun, catch.Shake = frames + SPARE_FRAMES, "Light"
	return catch
end

-- A dummy's body is kept upright and turned by the server. While it hangs from his hand the two would pull against each other.
local function letHang(cast: Cast, victim: Fighter)
	local turner = victim.Root:FindFirstChild("Turner") :: AlignOrientation?
	if turner then
		turner.Enabled = false
		cast.Maid:Add(function()
			Puppets.face(victim, victim.Root.CFrame.LookVector)
			turner.Enabled = true
		end)
	end
end

function KingToss.run(cast: Cast)
	local move, fighter = cast.Move, cast.Fighter
	local hit, hold = move.Hit :: any, cast.Params.HoldFrames
	cast.Params = table.clone(cast.Params)
	cast.Params.MaxTargets = 1
	cast:Startup()
	local victim = cast:Sweep(move.Active, catchHit(hit, hold))[1]
	if not victim then
		cast:Become("SpareKing")
		return
	end
	local at = cast.Params.HoldOffset
	cast:Say("KingToss")
	cast:Show("KingTossHold", { Victim = victim.Id })
	if Grabs.hold(cast, victim, CFrame.new(at[1], at[2], at[3]) * CFrame.Angles(0, math.pi, 0), "KingTossHeld") then
		letHang(cast, victim)
		cast:Wait(hold)
		Grabs.release(cast, victim)
		cast:Show("KingTossThrow", { Victim = victim.Id })
		if cast:Give(victim, hit) == "Hit" then
			flying[fighter] = {
				Body = victim,
				Until = Fighters.time(fighter) + hit.Down / 60,
				Met = { [victim] = true, [fighter] = true },
				Hit = cast.Params.BodyHit,
			}
		end
	end
	cast:Recover()
end

-- Every tick of the one who threw: has the flying one met somebody?
function KingToss.step(fighter: Fighter)
	local flight = flying[fighter]
	if not flight then
		return
	end
	local body = flight.Body
	if Fighters.time(fighter) > flight.Until or Fighters.get(body.Id) ~= body or body.Arena ~= fighter.Arena then
		flying[fighter] = nil
		return
	end
	local at = body.Root.Position
	for _, other in Fighters.near(fighter.Arena, at, BODY_WIDE + BODY_HIGH) do
		local apart = other.Root.Position - at
		local touches = math.abs(apart.Y) <= BODY_HIGH and Vector3.new(apart.X, 0, apart.Z).Magnitude <= BODY_WIDE
		if touches and not flight.Met[other] then
			flight.Met[other] = true
			Hits.deal(fighter, other, flight.Hit, { MoveId = "KingToss", Family = "Area", From = at })
		end
	end
end

return KingToss
