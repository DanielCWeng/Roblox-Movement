--!strict
-- Good Game, shot by shot: a handshake as it should be, something behind them, and it sits down. docs/v3/scenes/anna.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Moves = require("../Cow/Moves")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local P: any = Moves.Poses
local APART = -3.1 -- where the other one stands
local THEM = CFrame.new(0, 0, APART) * Props.FACING

local function polite(stage: Stage)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.bell(own, false)
	end
	stage:Rim(1, Look.Moon, { Side = 1, Width = 0.08 })
	stage:Rim(2, Look.Milk, { Side = -1, Width = 0.08 })
	stage:Grade(Props.Evening)
end

-- Two hands, up and down, exactly as it is done.
local function goodGame(stage: Stage)
	polite(stage)
	stage:Pose(1, "Shake", { Fade = 0.08, Speed = 1.15 })
	stage:Pose(2, "Shake", { Fade = 0.08, Speed = 1.15 })
	stage:Face(1, "Grin")
	stage:Face(2, "Calm")
	stage:Sound("Hands", 0.24)
	Props.wind(stage, Vector3.new(3, 0, 2))
	Props.sparks(stage, Vector3.new(0, 4, -1.6), Vector3.new(0.5, 0.8, 0), Look.Moon)
	stage:Each(function()
		stage:Place(1, CFrame.identity)
		stage:Place(2, THEM)
	end)
end

-- Something big comes backwards into the picture. The other one still smiles.
local TURNS = 0.75

local function behindYou(stage: Stage)
	polite(stage)
	stage:Pose(1, "Shake", { Fade = 0, From = 0.7, Speed = 0.5 })
	stage:Pose(2, "Shake", { Fade = 0, From = 0.7, Speed = 0.5 })
	stage:Pose(2, "LookUp", { At = TURNS, Fade = 0.14, From = 0.2 })
	stage:Face(2, "Grin")
	stage:Face(2, "Shock", TURNS + 0.1)
	stage:Sound("SceneBell", 0.2)
	stage:Sound("SceneBell", 0.7)
	stage:Sound("Rises", 0.4)
	Props.wind(stage, Vector3.new(2, 0, 2))
	stage:Each(function()
		stage:Place(1, CFrame.identity)
		stage:Place(2, THEM)
	end)
	Props.cow(stage, Props.hers(), function(t)
		local u = Look.out(t / 1.05)
		return {
			At = CFrame.new(0.2, 0, -14.5 + 7.2 * u),
			Speed = if u < 0.98 then 6 else 0,
			Pose = if u < 0.98
				then nil
				else { Tail = { -60, 0, 20 * math.sin(t * 14) }, Body = { 3, 0, 0, 0, 0.1, 0 } },
		}
	end)
end

-- And down. She has had a long day. The hand is still there, so it is shaken once more.
local HITS = 0.3 -- seconds into the shot; with the first two that is the mark Hit
local SEAT = CFrame.new(0.2, 0, -6.3)

local function sheSits(stage: Stage)
	polite(stage)
	stage:Pose(1, "OhNo", { Fade = 0, From = 0.1 })
	stage:Pose(2, "LookUp", { Fade = 0, From = 0.5 })
	stage:Pose(2, "Struck", { At = HITS, Fade = 0, From = 0.3, Speed = 0.1 })
	stage:Face(2, "Shut", HITS)
	stage:Impact(HITS, Impacts.sits(Vector3.new(0, 2.2, APART - 0.6)))
	stage:Sound("SitsDown", HITS)
	stage:Shake(HITS, Vector3.new(0, 0.9, 0), 0.55, 4)
	Air.dust(stage, HITS, Vector3.new(0, 0, APART - 1), 10, { Count = 30, Size = 1.3 })
	Air.shock(stage, HITS, Vector3.new(0, 0.3, APART - 1), 24, Look.Milk, 0.4)
	Air.shatter(stage, HITS, Vector3.new(0, 0, APART - 1), 5, { Hang = 0.3 })
	Props.moo(stage, HITS + 0.02, Vector3.new(0, 0, APART - 1), 3, 17, 2.2, 0.5)
	Props.wind(stage, function(t)
		return Vector3.new(0, 0, if t < HITS then 2 else 32 * math.exp(-(t - HITS) * 3))
	end)
	stage:Once(HITS, function()
		Fx.crack(stage.Origin * Vector3.new(0, 0, APART - 1), 8)
	end)
	stage:Each(function(t)
		stage:Place(1, CFrame.identity)
		-- Flat on their back under her, arms and a head this side of it.
		stage:Place(
			2,
			if t < HITS
				then THEM
				else CFrame.new(0.2, 0.55, APART - 2.2) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.new(
					0,
					-3.2,
					0
				)
		)
	end)
	Props.cow(stage, Props.hers(), function(t)
		if t < HITS then
			local u = (t / HITS) ^ 2
			return { At = SEAT, Pose = Moves.blend(P.Rears, P.Sits, u * 0.6), Up = 1.6 * (1 - u) }
		end
		local since = t - HITS
		local bounce = 0.5 * math.exp(-since * 6) * math.abs(math.cos(since * 13))
		local looks = Look.smooth((since - 0.55) / 0.3)
		return {
			At = SEAT,
			Pose = Moves.plus(P.Sits, {
				Head = { 0, -26 * looks, 0 },
				Neck = { 0, -22 * looks, 0 },
				Jaw = { -7 * math.max(0, math.sin(since * 11)), 0, 0 },
			}),
			Up = bounce,
			Lids = 0.8,
		}
	end)
end

local function handBack(stage: Stage)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.bell(own, true)
	end
end

return {
	["Good game"] = goodGame,
	["Behind you"] = behindYou,
	["She sits"] = sheSits,
	["Hand back"] = handBack,
}
