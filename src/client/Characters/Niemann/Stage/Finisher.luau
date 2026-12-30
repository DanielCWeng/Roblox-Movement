--!strict
-- Speaks for Itself, shot by shot: a tap, a walk, a microphone. The hit comes when it lands. docs/v3/scenes/niemann.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Hands = require("../../../Moves/Hands")
local Impacts = require("./Impacts")
local Props = require("./Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local TAPS_AT = 0.42
local LETS_GO, LANDS_AT = 0.2, 0.78 -- into "Behind him": the fingers, the floor
local SILENCE = 0.16 -- the microphone lies there, and nothing happens. Then it does
local GOLD = Glitter.Gold

-- What hangs in the light of an empty theatre.
local function dust(stage: Stage, middle: Vector3)
	Air.motes(stage, middle, Vector3.new(12, 8, 12), {
		Color = Color3.fromRGB(255, 232, 170),
		Glow = true,
		Count = 30,
		Size = 0.055,
		Wind = Vector3.new(0.2, 0.25, 0),
	})
end

-- A light on somebody for this shot. Returns a function that says where, in scene coordinates.
local function spotlight(stage: Stage, width: number): (CFrame, number) -> ()
	local place, off = Glitter.spotlight(stage.Origin, width, if stage.Close then 0 else 18)
	stage.Maid:Add(off)
	return function(at, brightness)
		place(stage.Origin * at, brightness)
	end
end

local function tap(stage: Stage)
	stage:World("Spot")
	stage:Strike(1, "Pokes", TAPS_AT, { Speed = 0.3 })
	Props.lend(stage, 2, "Tapped", "Stand", { Speed = 0, Fade = 0 })
	Props.lend(stage, 2, "Tapped", "Stand", { At = TAPS_AT - 0.1, Speed = 0.7 })
	stage:Face(2, "Shock", TAPS_AT + 0.25)
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Rim(2, Glitter.Raspberry, { Side = 1 })
	stage:Focus(7, 3, 0.4)
	stage:Sound("SceneBoop", TAPS_AT)
	dust(stage, Vector3.new(0, 4, -2))
	stage:Sound("SceneLight")
	local light = spotlight(stage, 9)
	local own = stage.Cast[1] :: Body?
	stage:Each(function(t)
		light(CFrame.new(0, 0, -1.8), math.min(1, t * 20))
	end)
	if own then
		stage:Once(TAPS_AT, function()
			local finger = Hands.at(own, "Right")
			Fx.star(finger, 1.6, GOLD)
			Fx.ring(CFrame.lookAlong(finger, stage.Origin.LookVector), 2.2, 0.18, GOLD)
		end)
	end
end

local LEAVES = { From = Vector3.new(0.6, 0, 0), To = Vector3.new(2, 0, 5) } -- as in Scenes.luau

-- He leaves, straight at us. Behind him the other one looks for the wound.
local function heWalks(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "WalksOff")
	Props.lend(stage, 2, "ChecksChest", "LookAround")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, Glitter.Raspberry, { Side = 1 })
	stage:Sound("SceneSteps")
	dust(stage, Vector3.new(0, 4, 0))
	local light = spotlight(stage, 7)
	stage:Each(function(t)
		light(Props.feet(stage, 1, CFrame.new(LEAVES.From:Lerp(LEAVES.To, t / stage.Seconds))), 1)
	end)
end

-- He holds out a microphone and lets go. It falls slower than anything falls, and lies there, and nothing happens. Then it does.
local function behindHim(stage: Stage)
	stage:World("Spot")
	stage:Strike(1, "LetsGo", LETS_GO)
	stage:Pose(1, "HearsIt", { At = LANDS_AT - 0.1, From = 0.25 })
	Props.lend(stage, 2, "ChecksChest", "LookAround", { From = 0.5, Speed = 0.6 })
	Props.lend(stage, 2, "Flies", "Struck", { At = LANDS_AT, Fade = 0.03 })
	stage:Swell(0, LANDS_AT - 0.04)
	stage:Hold(LANDS_AT, SILENCE)
	stage:Impact(LANDS_AT + 0.01, Impacts.loud(2, 0))
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, Glitter.Raspberry, { Side = 1 })
	stage:Shake(LANDS_AT, Vector3.new(0.6, 0.5, 0), 0.5, -6)
	stage:Sound("SceneMicFalls", LANDS_AT - 0.03)
	stage:Blow("SceneThud", LANDS_AT + 0.01)
	dust(stage, Vector3.new(-2, 4, 4))
	local own, victim = stage.Cast[1] :: Body?, stage.Cast[2] :: Body?
	local light, theirs = spotlight(stage, 7), spotlight(stage, 6)
	local mic = Props.microphone(stage.Folder, stage.Maid, 2.4)
	local hand: Vector3? = nil
	local lands = stage.Origin * CFrame.new(2.4, 0, 2.4)
	local feet = Props.feet(stage, 2, CFrame.new(-11.5, 0, 11.5) * CFrame.Angles(0, math.pi, 0))
	local floor = (stage.Origin * feet).Position
	if victim then
		Air.dust(stage, LANDS_AT, feet.Position, 14, { Count = 26, Size = 1.4 })
		Air.shatter(stage, LANDS_AT, feet.Position, 9, { Hang = 0.35 })
	end
	local thrown = false
	stage:Each(function(t)
		light(Props.feet(stage, 1, CFrame.new(0, 0, 3)), 0.9)
		theirs(feet, 0.8)
		if own and (t < LETS_GO or not hand) then
			hand = Hands.at(own, "Right") - Vector3.new(0, 0.5, 0)
		end
		local falls = Props.part(t, LETS_GO, LANDS_AT)
		local since = t - LANDS_AT
		local jump = if since > 0 and since < 0.3 then math.sin(since / 0.3 * math.pi) * 0.9 else 0
		local rests = lands.Position + Vector3.new(0, 0.25 + jump, 0) + lands.RightVector * math.max(0, since) * 0.6
		mic:PivotTo(
			CFrame.new((hand or rests):Lerp(rests, falls ^ 1.7))
				* stage.Origin.Rotation
				* CFrame.Angles(math.pi * (1 - falls * 0.5) + math.max(0, since) * 4, 0.6 * falls, 0)
		)
		if not victim then
			return
		elseif since > 0 then
			-- Up and away from us, turning once, as if something very big had agreed with the finger.
			local u = 1 - math.exp(-since * 2.6)
			stage:Place(
				2,
				feet * CFrame.new(6 * u, 9 * u - 7 * since * since, -8 * u) * CFrame.Angles(since * 3.4, 0, since * 1.2)
			)
		end
		if since > 0 and not thrown then
			thrown = true
			local chest = floor + Vector3.new(0, 3.4, 0)
			local away = -(stage.Origin * feet).LookVector
			Fx.impact(CFrame.lookAlong(chest, away), "Heavy", GOLD)
			Fx.ring(CFrame.lookAlong(chest, away), 18, 0.55, GOLD)
			Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), 26, 0.5, GOLD)
			Fx.crack(floor, 14)
			Glitter.confetti(CFrame.lookAlong(chest, away + Vector3.new(0, 0.6, 0)), 40, 46, 0.8)
			for i = 1, 3 do
				Glitter.flashbulb(floor + Vector3.new(i * 7 - 14, 5 + i, 6), 3)
			end
			if own then
				Fx.dust((lands * CFrame.new(0, 0.2, 0)).Position, 2)
			end
		end
	end)
end

-- There is always another microphone.
local function handBack(stage: Stage)
	local own = stage.Cast[1] :: Body?
	if own then
		Glitter.confetti(
			CFrame.new(own.Root.Position + Vector3.new(0, 2, 0)) * CFrame.Angles(math.pi / 2, 0, 0),
			10,
			14,
			0.8
		)
	end
end

return {
	Tap = tap,
	["He walks"] = heWalks,
	["Behind him"] = behindHim,
	["Hand back"] = handBack,
}
