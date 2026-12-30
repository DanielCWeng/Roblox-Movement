--!strict
-- All the Stars Aligned, shot by shot. docs/v3/scenes/niemann.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Impacts = require("./Impacts")
local Lamps = require("../World/Lamps")
local Props = require("./Props")
local Results = require("../World/Results")
local Ride = require("../World/Ride")
local SceneStage = require("../../../Scenes/SceneStage")
local Show = require("../World/Show")
local Spots = require("../World/Spots")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local SNAP_AT = 1.02
local COLLAR = { Waits = 12 / 60, Speed = 0.24 } -- of his pose: where the flick begins, and how slowly he gets there
local LIGHTS_AT = 0.18 -- share of "The show" in which the place is only stars
local RULES = { "FOUR ROUNDS", "HE LANDS TWO SKILLS", "   HE WINS THE ROUND", "YOU STOP TWO", "   YOU WIN THE ROUND" }

-- Two fingers at his collar, for as long as it takes. A flick, a snap. No travelling: with the next picture it is just there.
local function collar(stage: Stage)
	local flick = SNAP_AT - 0.05
	stage:Pose(1, "Collar", { Speed = COLLAR.Speed })
	stage:Pose(1, "Collar", { At = flick, From = COLLAR.Waits, Fade = 0.03 })
	Props.everyVictim(stage, "Stand")
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Smear(1, "RightHand", flick, 0.12, Glitter.Gold)
	stage:Shake(SNAP_AT, Vector3.new(0, 0.05, 0), 0.14, 3)
	stage:Focus(6, 2.4, 0.5)
	stage:Grade(Props.Dusk)
	stage:Swell(0.1, flick)
	stage:Sound("SceneSnap", SNAP_AT)
	Air.motes(stage, Vector3.new(0, 4, -1), Vector3.new(9, 6, 9), {
		Color = Color3.fromRGB(255, 232, 170),
		Glow = true,
		Count = 24,
		Size = 0.06,
	})
	local own = stage.Cast[1]
	local hand = own and own.Model:FindFirstChild("RightHand") :: BasePart?
	if hand then
		stage:Once(SNAP_AT, function()
			Fx.star(hand.Position + Vector3.new(0, 0.4, 0), 2.2, Glitter.Gold)
		end)
	end
end

local RIDE = { From = -6, To = 236 } -- studs after the top of the hill

-- A man under the stars, and nothing else. Then every bulb of the place at once, and a train over the top.
local function theShow(stage: Stage)
	local lights = stage.Seconds * LIGHTS_AT
	stage:Pose(1, "Welcomes", { From = 0.1, At = lights - 0.1 })
	Props.everyVictim(stage, "LookAround")
	stage:Sound("SceneBand", lights)
	stage:Sound("SceneShow", lights + 0.1)
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Shake(lights, Vector3.new(0, 0.3, 0), 0.3, -3)
	local show = Props.show(stage)
	if not show then
		return
	end
	Show.light(show, 0)
	Lamps.show(show.Results.Lamps, "----")
	Results.say(show.Results, "ALL THE STARS ALIGNED")
	stage:Once(lights, function()
		Show.light(show, 1)
		Results.light(show.Results, 1)
	end)
	for i = 0, 2 do
		stage:Once(lights + 0.05 + i * 0.4, function()
			Show.cheer(show, 1.6, 5)
			for side = -1, 1, 2 do
				local at = show.Center * CFrame.new(side * (24 + i * 7), 1, 26)
				Glitter.confetti(at * CFrame.Angles(math.pi / 2, 0, 0), 22, 60, 0.4)
			end
		end)
	end
	stage:Each(function(t)
		-- Slowly over the top, then all at once.
		local u = t / stage.Seconds
		Ride.put(show.Ride, Ride.Crest + RIDE.From + (RIDE.To - RIDE.From) * u ^ 1.8)
	end)
end

-- Nobody is here. The lamps count to four, the flaps say what counts, and his name stays where it is: last.
local function theRules(stage: Stage)
	stage:Sound("SceneHost")
	stage:Sound("SceneDing", 0.9)
	local show = Props.show(stage)
	if not show then
		return
	end
	Results.say(show.Results, "THE RULES")
	stage:Each(function(t)
		Results.write(show.Results, RULES, Props.part(t, 0.04, 0.6))
		local count = math.floor(Props.part(t, 0.1, 0.85) * 4.99)
		Lamps.show(
			show.Results.Lamps,
			if t > 0.95 then "----" else string.rep("-", math.max(0, count - 1)) .. (if count > 0 then "R" else "")
		)
	end)
end

local MARK = CFrame.new(0, 0, -16) * CFrame.Angles(0, math.pi, 0)
local FOUND, LIFTS, BOLTS = 0.22, 0.62, 0.85 -- seconds: the light, the podium, its bolts

-- They stand in the dark. A light looks for them and finds them, a podium comes up, and it shuts round their shoes.
local function inTheSpotlight(stage: Stage)
	stage:Sound("SceneLight", FOUND)
	stage:Swell(FOUND, BOLTS - 0.06)
	stage:Slow(BOLTS - 0.06, 0.2, 0.12)
	stage:Blow("SceneThud", BOLTS)
	stage:Sound("SceneApplause", BOLTS + 0.12)
	stage:Impact(BOLTS, Impacts.caught(2))
	stage:Shake(BOLTS, Vector3.new(0, 0.6, 0), 0.35, 4)
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			stage:Rim(index, Glitter.Gold, { Side = 1, At = FOUND })
			stage:Face(index, "Shock", BOLTS)
		end
	end
	Air.dust(stage, BOLTS, Vector3.new(0, 0, -16), 7, { Count = 16, Size = 0.9 })
	Props.everyVictim(stage, "LookAround", { From = 0.2 })
	Props.everyVictim(stage, "Trapped", { At = LIFTS, From = 0.1 })
	local show = Props.show(stage)
	if show then
		Show.light(show, 0)
		stage:Once(BOLTS, function()
			Show.light(show, 1)
			Show.cheer(show, 1.4, 6)
		end)
	end
	local list: { { Index: number, Parts: { BasePart }, Bolts: { BasePart }, Feet: CFrame } } = {}
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 and stage.Close then
			local function add(size: Vector3, color: Color3, neon: boolean?): BasePart
				local part = Build.part("Block", size, CFrame.identity, color, {
					Anchored = true,
					Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
				})
				part.Parent = stage.Folder
				stage.Maid:Add(part)
				return part
			end
			table.insert(list, {
				Index = index,
				Feet = SceneStage.turnTo(index) * MARK,
				Parts = {
					add(Vector3.new(5, 1.2, 5), Glitter.Raspberry),
					add(Vector3.new(5.3, 0.25, 5.3), Glitter.Gold),
				},
				Bolts = {
					add(Vector3.new(1.2, 0.6, 2.2), Glitter.Night),
					add(Vector3.new(1.2, 0.6, 2.2), Glitter.Night),
				},
			})
		end
	end
	stage:Once(BOLTS, function()
		for _, one in list do
			local waist = stage.Origin * one.Feet * CFrame.new(0, 1.6, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			Fx.squares(waist, 8, 10, Glitter.Gold)
		end
	end)
	stage:Each(function(t)
		local up = Props.over(Props.part(t, LIFTS - 0.2, LIFTS))
		local closed = Props.part(t, LIFTS, BOLTS) ^ 2
		for _, one in list do
			local top = one.Feet * CFrame.new(0, up * 1.2, 0)
			stage:Place(one.Index, top)
			local at = stage.Origin * top
			one.Parts[1].CFrame = at * CFrame.new(0, -0.6, 0)
			one.Parts[2].CFrame = at * CFrame.new(0, -0.12, 0)
			for i, bolt in one.Bolts do
				local side = i * 2 - 3
				bolt.CFrame = at * CFrame.new(side * (0.95 + 1.6 * (1 - closed)), 0.3, 0)
			end
		end
		if show and show.Spots and list[1] then
			local feet = stage.Origin * list[1].Feet
			Spots.point(show.Spots, feet.Position + Vector3.new(0, 1.2 * up, 0), Props.part(t, FOUND, FOUND + 0.06))
		end
	end)
end

local PUSH_AT = 0.78 -- he pushes the microphone over

local function noComment(stage: Stage)
	stage:Pose(1, "LeansToMic", { Speed = 0.85 })
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Shake(PUSH_AT + 0.3, Vector3.new(0, 0.12, 0), 0.2, 2)
	stage:Sound("SceneBreath", 0.18)
	stage:Sound("SceneMicFalls", PUSH_AT + 0.1)
	local show = Props.show(stage)
	local own = stage.Cast[1] :: Body?
	if show and show.Spots and own then
		Spots.point(show.Spots, stage.Origin.Position, 0.7)
	end
	if not stage.Close then
		return
	end
	Props.micStand(stage, CFrame.new(0.12, 0, -2.35), PUSH_AT)
end

return {
	Collar = collar,
	["The show"] = theShow,
	["The rules"] = theRules,
	["In the spotlight"] = inTheSpotlight,
	["No comment"] = noComment,
}
