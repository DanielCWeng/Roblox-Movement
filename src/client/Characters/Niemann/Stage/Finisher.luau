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

local HIT_AT = 0.35 -- into "Behind him": thud and damage are one
local TAPS_AT = 0.11
local SILENCE = 0.08 -- the microphone lies there, and nothing happens. Then it does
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
	stage:Pose(1, "Pokes")
	Props.lend(stage, 2, "Tapped", "Stand")
	stage:Impact(TAPS_AT, Impacts.boop(1))
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = -1 })
	stage:Rim(2, Glitter.Raspberry, { Side = 1 })
	stage:Focus(7, 3, 0.4)
	stage:Sound("SceneBoop", TAPS_AT)
	dust(stage, Vector3.new(0, 4, -2))
	stage:Sound("SceneLight")
	local light = spotlight(stage, 9)
	local own = stage.Cast[1] :: Body?
	local touched = false
	stage:Each(function(t)
		light(CFrame.new(0, 0, -1.8), math.min(1, t * 20))
		if own and t >= TAPS_AT and not touched then
			touched = true
			local finger = Hands.at(own, "Right")
			Fx.star(finger, 1.6, GOLD)
			Fx.ring(CFrame.lookAlong(finger, stage.Origin.LookVector), 2.2, 0.18, GOLD)
		end
	end)
end

local LEAVES = { From = Vector3.new(0.6, 0, 0), To = Vector3.new(2, 0, 5) } -- as in Scenes.luau

-- He leaves. The other one looks for the wound.
local function heGoes(stage: Stage)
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

local OPENS = 0.16 -- the fingers

local function theMic(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "LetsGo")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Sound("SceneAir", 0.1)
	dust(stage, Vector3.new(1, 3, -1))
	local own = stage.Cast[1] :: Body?
	if not own then
		return
	end
	local mic = Props.microphone(stage.Folder, stage.Maid, 1.9)
	local light = spotlight(stage, 7)
	local from: Vector3? = nil
	stage:Each(function(t)
		light(Props.feet(stage, 1, CFrame.new(0, 0, 0.9)), 0.8)
		local hand = Hands.at(own, "Right")
		if t < OPENS or not from then
			from = hand + Vector3.new(0, -0.5, 0)
		end
		-- Slower than anything falls.
		local u = Props.part(t, OPENS, stage.Seconds)
		local where = (from :: Vector3) - Vector3.new(0, 2.1 * u ^ 1.6, 0)
		mic:PivotTo(CFrame.new(where) * stage.Origin.Rotation * CFrame.Angles(math.pi + u * 0.9, 0, u * 1.3))
	end)
end

local function behindHim(stage: Stage)
	stage:World("Spot")
	stage:Pose(1, "HearsIt")
	Props.lend(stage, 2, "ChecksChest", "LookAround", { From = 0.7 })
	Props.lend(stage, 2, "Flies", "Struck", { At = HIT_AT, Fade = 0.03 })
	stage:Hold(HIT_AT, SILENCE)
	stage:Impact(HIT_AT + 0.01, Impacts.loud(2, 0))
	stage:Face(1, "Smug")
	stage:Rim(1, GOLD, { Side = 1 })
	stage:Rim(2, Glitter.Raspberry, { Side = 1 })
	stage:Shake(HIT_AT, Vector3.new(0.6, 0.5, 0), 0.5, -6)
	stage:Sound("SceneThud", HIT_AT)
	dust(stage, Vector3.new(-2, 4, 4))
	local own, victim = stage.Cast[1] :: Body?, stage.Cast[2] :: Body?
	local light = spotlight(stage, 7)
	local mic = Props.microphone(stage.Folder, stage.Maid, 1.7)
	local lands = stage.Origin * CFrame.new(2.4, 0, 2.4)
	local feet = Props.feet(stage, 2, CFrame.new(-9, 0, 14) * CFrame.Angles(0, math.pi, 0))
	local floor = (stage.Origin * feet).Position
	if victim then
		Air.dust(stage, HIT_AT, feet.Position, 14, { Count = 26, Size = 1.4 })
		Air.shatter(stage, HIT_AT, feet.Position, 9, { Hang = 0.35 })
	end
	local thrown = false
	stage:Each(function(t)
		light(Props.feet(stage, 1, CFrame.new(0, 0, 3)), 0.9)
		local falls = Props.part(t, 0, HIT_AT)
		local since = t - HIT_AT
		local jump = if since > 0 and since < 0.3 then math.sin(since / 0.3 * math.pi) * 0.9 else 0
		mic:PivotTo(
			lands
				* CFrame.new(math.max(0, since) * 0.6, 0.25 + 1.8 * (1 - falls * falls) + jump, 0)
				* CFrame.Angles(math.pi * (0.8 - falls * 0.3) + math.max(0, since) * 4, 0.6, 0)
		)
		if not victim then
			return
		elseif since > 0 then
			-- Up and away from us, turning once, as if something very big had agreed with the finger.
			local u = 1 - math.exp(-since * 2.6)
			stage:Place(
				2,
				feet * CFrame.new(0, 11 * u - 9 * since * since, -20 * u) * CFrame.Angles(since * 3.4, 0, since * 1.2)
			)
		end
		if since >= 0 and not thrown then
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
	["He goes"] = heGoes,
	["The mic"] = theMic,
	["Behind him"] = behindHim,
	["Hand back"] = handBack,
}
