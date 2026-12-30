--!strict
-- All the Stars Aligned, shot by shot. docs/v3/scenes/niemann.md

local Bystanders = require("../../../Scenes/Bystanders")
local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local HeroHand = require("../../../Model/HeroHand")
local Impacts = require("./Impacts")
local Lamps = require("../World/Lamps")
local Props = require("./Props")
local Results = require("../World/Results")
local Ride = require("../World/Ride")
local SceneStage = require("../../../Scenes/SceneStage")
local Show = require("../World/Show")
local Sign = require("../Sign")
local Spots = require("../World/Spots")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local SNAP_AT = 0.36
local ARRIVES = 0.03 -- into "Snap": the pictures
local RULES = { "FOUR ROUNDS", "HE LANDS TWO SKILLS", "   HE WINS THE ROUND", "YOU STOP TWO", "   YOU WIN THE ROUND" }

local function collar(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "Collar", { Speed = 0.72 })
	Props.everyVictim(stage, "Stand")
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Twos(0, SNAP_AT - 0.04)
	stage:Smear(1, "RightHand", SNAP_AT - 0.05, 0.12, Glitter.Gold)
	stage:Shake(SNAP_AT, Vector3.new(0, 0.05, 0), 0.14, 3)
	stage:Focus(6, 2.4, 0.5)
	stage:Grade(Props.Dusk)
	stage:Sound("SceneSnap", SNAP_AT)
	Air.motes(stage, Vector3.new(0, 4, -1), Vector3.new(9, 6, 9), {
		Color = Color3.fromRGB(255, 232, 170),
		Glow = true,
		Count = 24,
		Size = 0.06,
	})
	local own = stage.Cast[1]
	local hand = own and own.Model:FindFirstChild("RightHand") :: BasePart?
	local snapped = false
	stage:Each(function(t)
		if hand and not snapped and t >= SNAP_AT then
			snapped = true
			Fx.star(hand.Position + Vector3.new(0, 0.4, 0), 2.2, Glitter.Gold)
		end
	end)
end

-- The plate is blank, twice; then it isn't. Each turn takes longer than the one before.
local TURNS = { { 0.04, 0.12 }, { 0.14, 0.26 }, { 0.3, 0.52 } } -- seconds from and to

local function namePlate(stage: Stage)
	stage:World("Table")
	stage:Sound("ScenePlate", 0.04)
	stage:Shake(TURNS[3][2], Vector3.new(0, 0.06, 0), 0.18, 2)
	stage:Focus(6, 2, 0.5)
	Air.motes(stage, Vector3.new(0, 4, 0), Vector3.new(8, 4, 8), {
		Color = Color3.fromRGB(255, 232, 170),
		Glow = true,
		Count = 26,
		Size = 0.035,
	})
	if not stage.Close then
		return
	end
	local plate = Build.part("Block", Vector3.new(4.3, 1.5, 0.16), CFrame.identity, Glitter.Ivory, { Anchored = true })
	local trim = Build.part("Block", Vector3.new(4.5, 1.7, 0.1), CFrame.identity, Glitter.Gold, {
		Anchored = true,
		Material = Enum.Material.Metal,
	})
	plate.Parent, trim.Parent = stage.Folder, stage.Folder
	stage.Maid:Add(plate)
	stage.Maid:Add(trim)
	Sign.write(plate, "WILD CARD", Glitter.Raspberry, { Fill = UDim2.fromScale(0.9, 0.66) })
	for side = -1, 1, 2 do
		local post = Build.part(
			"Block",
			Vector3.new(0.16, 2, 0.3),
			stage.Origin * CFrame.new(2.4 * side, 3.1, 0),
			Glitter.Gold,
			{ Anchored = true, Material = Enum.Material.Metal }
		)
		post.Parent = stage.Folder
		stage.Maid:Add(post)
	end
	local own = stage.Cast[1] :: Body?
	local cuff = if own then own.Costume.CuffRight :: any else nil
	local hand = HeroHand.new(Build.rgb(Costume.Skin), if cuff then cuff.Color else Glitter.Raspberry, false)
	hand.Model:ScaleTo(0.9)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	hand:Pose("Pinch", 1)
	-- The three half turns end with the written side towards us.
	local at = stage.Origin * CFrame.new(0, 3.35, 0)
	stage:Each(function(t)
		local turned, push = 0, 0
		for _, turn in TURNS do
			local u = Props.part(t, turn[1], turn[2])
			turned += 1 - (1 - u) ^ 2.2
			push = math.max(push, math.sin(math.min(u * 1.6, 1) * math.pi))
		end
		plate.CFrame = at * CFrame.Angles(turned * math.pi, 0, math.pi)
		trim.CFrame = plate.CFrame
		local leaves = Props.smooth(Props.part(t, 0.42, 0.62))
		hand.Model:PivotTo(
			at
				* CFrame.new(2.5 + leaves * 3, 0.1 + push * 0.6 + leaves * 0.6, 1.9 + leaves * 1.4)
				* Build.turn(18 - push * 26, 42, 10)
		)
	end)
end

-- No travelling. It is just there.
local function snap(stage: Stage)
	stage:Pose(1, "Collar", { From = 0.36, Speed = 0.3 })
	stage:Impact(ARRIVES, Impacts.show())
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Shake(ARRIVES, Vector3.new(0, 0.3, 0), 0.25, -4)
	Props.everyVictim(stage, "Stand")
	stage:Sound("SceneBand")
	local show = Props.show(stage)
	if show then
		Lamps.show(show.Results.Lamps, "----")
		Results.say(show.Results, "ALL THE STARS ALIGNED")
		Ride.put(show.Ride, Ride.Crest - 14)
		Show.cheer(show, 1.4, 6)
	end
end

local RIDE = { From = -6, To = 236 } -- studs after the top of the hill

local function theShow(stage: Stage)
	stage:Pose(1, "Welcomes", { From = 0.15 })
	Props.everyVictim(stage, "LookAround")
	stage:Sound("SceneShow")
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Whip(stage.Seconds * 0.24, 0.2, 180)
	local show = Props.show(stage)
	if not show then
		return
	end
	Show.cheer(show, 1.6, 6)
	local thrown = 0
	stage:Each(function(t)
		-- Slowly over the top, then all at once.
		local u = t / stage.Seconds
		Ride.put(show.Ride, Ride.Crest + RIDE.From + (RIDE.To - RIDE.From) * u ^ 1.8)
		if stage.Close and thrown < 2 and t > 0.3 + thrown * 0.4 then
			thrown += 1
			for side = -1, 1, 2 do
				local at = show.Center * CFrame.new(side * (24 + thrown * 8), 1, 26)
				Glitter.confetti(at * CFrame.Angles(math.pi / 2, 0, 0), 26, 60, 0.4)
			end
			Show.cheer(show, 1.6, 4)
		end
	end)
end

-- Nobody is here. The lamps count to four, the flaps say what counts, and his name stays where it is: last.
local function theRules(stage: Stage)
	stage:Sound("SceneHost")
	stage:Sound("SceneDing", 0.76)
	local show = Props.show(stage)
	if not show then
		return
	end
	Results.say(show.Results, "THE RULES")
	stage:Each(function(t)
		Results.write(show.Results, RULES, Props.part(t, 0.04, 0.62))
		local count = math.floor(Props.part(t, 0.08, 0.6) * 4.99)
		Lamps.show(
			show.Results.Lamps,
			if t > 0.72 then "----" else string.rep("-", math.max(0, count - 1)) .. (if count > 0 then "R" else "")
		)
	end)
end

local MARK = CFrame.new(0, 0, -16) * CFrame.Angles(0, math.pi, 0)
local LIFTS, BOLTS = 0.18, 0.34 -- seconds

-- A podium comes up under everybody but him, and shuts round their shoes.
local function inTheSpotlight(stage: Stage)
	stage:Sound("SceneApplause", 0.1)
	stage:Sound("SceneLight", 0)
	stage:Sound("SceneThud", BOLTS)
	stage:Impact(BOLTS, Impacts.caught(2))
	stage:Shake(BOLTS, Vector3.new(0, 0.6, 0), 0.35, 4)
	Props.everyVictim(stage, "Shield", { At = BOLTS + 0.1, Fade = 0.12 })
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			stage:Rim(index, Glitter.Gold, { Side = 1, At = LIFTS })
			stage:Face(index, "Shock", BOLTS)
		end
	end
	Air.dust(stage, BOLTS, Vector3.new(0, 0, -16), 7, { Count = 16, Size = 0.9 })
	Props.everyVictim(stage, "Trapped", { From = 0.1 })
	local show = Props.show(stage)
	if show then
		Show.cheer(show, 1, 5)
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
	local shut = false
	stage:Each(function(t)
		local up = Props.over(Props.part(t, 0.02, LIFTS))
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
			Spots.point(show.Spots, feet.Position + Vector3.new(0, 1.2 * up, 0), math.min(1, t * 14))
		end
		if t >= BOLTS and not shut then
			shut = true
			for _, one in list do
				Fx.squares(
					stage.Origin * one.Feet * CFrame.new(0, 1.6, 0) * CFrame.Angles(math.pi / 2, 0, 0),
					8,
					10,
					Glitter.Gold
				)
			end
		end
	end)
end

local PUSH_AT = 0.66 -- he pushes the microphone over

local function noComment(stage: Stage)
	stage:Pose(1, "LeansToMic")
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
	["Name plate"] = namePlate,
	Snap = snap,
	["The show"] = theShow,
	["The rules"] = theRules,
	["In the spotlight"] = inTheSpotlight,
	["No comment"] = noComment,
}
