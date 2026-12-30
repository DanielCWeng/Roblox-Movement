--!strict
--[[
	Shockwave: Table Slam and Every Table. The front runs along the ground and hits whom it passes, unless their feet are off
	the floor. Players see the front a little later than we do, and their jump reaches us later still: so whoever could
	jump is judged after that delay, and any moment in the air since then has saved them.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hitbox = require("../../Fight/Hitbox")
local Wave = require("@game/ReplicatedStorage/Shared/Core/Wave")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local HALF_BODY = 2 -- studs, and what somebody runs in a frame or two
local Network = Config.Feel.Network

-- Frames that pass before a jump made in time has reached us.
local function patience(victim: Fighter, most: number): number
	if not victim.Player or not FighterState.canAct(victim.State, Fighters.time(victim)) then
		return 0
	end
	local seconds = victim.Player:GetNetworkPing() + Network.SmoothingSeconds + Network.BodyDelaySeconds
	return math.ceil(math.min(seconds, most) * 60)
end

local function distance(at: CFrame, victim: Fighter): number
	local away = victim.Root.Position - at.Position
	return Vector3.new(away.X, 0, away.Z).Magnitude
end

-- What stands around takes the blow at once and whole: minions, shells, the furniture of the map.
local function breakThings(cast: Cast, at: CFrame)
	local params = cast.Params
	cast.Params = table.clone(params)
	cast.Params.MaxTargets = 0
	cast:Strike(nil, at)
	cast.Params = params
end

return function(cast: Cast)
	local move, params = cast.Move, cast.Params
	local hit = move.Hit :: any
	local radius: number = hit.Shape.Radius
	local waiting: { [Fighter]: number } = {} -- the frame in which they are judged
	local passed: { [Fighter]: boolean } = {}

	-- A finisher takes both of them into its scene, and the wave ends there.
	local function isOver(): boolean
		return cast.Fighter.Cast ~= cast
	end
	local function judge(frame: number)
		for victim, due in waiting do
			if isOver() then
				return
			elseif Ground.isAirborne(victim) then
				waiting[victim] = nil
				cast:Show("Jumped", { Victim = victim.Id })
			elseif frame >= due then
				waiting[victim] = nil
				cast:Give(victim)
			end
		end
	end

	cast:Startup()
	local at = cast:Here()
	breakThings(cast, at)
	local frame, run = 0, Wave.frames(radius, params :: any)
	while frame <= run or next(waiting) do
		if frame <= run then
			for _, victim in Hitbox.find(cast.Fighter, hit.Shape, at) do
				if
					not passed[victim]
					and Wave.passes(distance(at, victim), frame, radius, params :: any, HALF_BODY)
				then
					passed[victim] = true
					waiting[victim] = frame + patience(victim, params.JumpGraceSeconds)
				end
			end
		end
		judge(frame)
		if isOver() then
			return
		end
		frame += 1
		cast:Wait(1)
	end
	if cast.MoveId == "TableSlam" then
		cast:Say("TableSlam")
	end
	-- Waiting for somebody's jump must not make him stand there for longer.
	cast:Wait(move.Startup + move.Active + move.Recovery - cast:Frame() + 1)
end
