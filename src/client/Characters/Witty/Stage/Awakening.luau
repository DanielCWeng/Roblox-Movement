--!strict
-- The Big King, shot by shot. docs/v3/scenes/witty.md

local Air = require("../../../Scenes/Air")
local Bystanders = require("../../../Scenes/Bystanders")
local ClientTypes = require("../../../ClientTypes")
local Colossus = require("./Colossus")
local Fx = require("../../../Fx/Fx")
local Glow = require("../Glow")
local Impacts = require("./Impacts")
local Marks = require("../../../Scenes/Marks")
local Paint = require("../Paint")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local MOUTH = Vector3.new(0, 4.7, -0.9)
local SCREAMS_AT = 0.14
local EYES_OPEN = 0.72 -- share of "The sheet"
local DUCKS = 0.3 -- seconds in which he is gone again

-- The one of this scene; the first shot that needs him sends for him.
local function colossus(stage: Stage): Colossus.Colossus
	local known = stage.Memory.Colossus
	if not known then
		known = Colossus.new(Colossus.place(stage.Origin, stage.Close), stage.Folder)
		stage.Memory.Colossus = known
		stage.SceneMaid:Add(known.Destroy)
	end
	return known
end

-- Leaves, dust, a bit of paper: everything loose goes in at his mouth.
local function breathIn(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "BreathesIn")
	stage:Twos(0, stage.Seconds)
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Focus(5.4, 1.6, 0.5)
	stage:Grade(Props.Dusk)
	stage:Draw(stage.Seconds - 0.16, 0.16, Marks.lines(Paint.Bone, { Inner = 1, Wide = 0.03, Count = 30 }))
	stage:Sound("SceneInhale")
	local random = Random.new(9)
	local bits = {}
	for i = 1, 34 do
		local part = Props.scrap(stage, i)
		local turn = random:NextNumber(-2.4, 2.4)
		bits[i] = {
			Part = part,
			From = Vector3.new(math.sin(turn) * 9, random:NextNumber(0.2, 6), -math.cos(turn) * 9 - 1),
			Born = random:NextNumber(-0.1, stage.Seconds * 0.6),
		}
	end
	stage:Each(function(t)
		for i, one in bits do
			local u = math.clamp((t - one.Born) / 0.32, 0, 1)
			local at = one.From:Lerp(MOUTH, u * u)
			one.Part.CFrame = stage.Origin * CFrame.new(at) * CFrame.Angles(t * 9 + i, i, t * 7)
			one.Part.Transparency = if u <= 0 or u >= 1 then 1 else 0
		end
	end)
end

-- Nothing. Rings go out from his mouth and nobody hears them.
local function noSound(stage: Stage)
	Bystanders.clear(stage)
	stage:Pose(1, "Screams", { From = 0.05 })
	stage:Impact(SCREAMS_AT, Impacts.scream())
	stage:Rim(1, Paint.Green, { Side = -1 })
	stage:Shake(SCREAMS_AT, Vector3.new(0.12, 0.12, 0), 0.5, 5)
	stage:Grade({ Brightness = -0.12, Contrast = 0.2, Saturation = -0.75, TintColor = Color3.fromRGB(196, 220, 236) })
	if not stage.Close then
		return
	end
	local rings = {}
	for i = 1, 4 do
		rings[i] = Glow.circle(20, Paint.Bone)
		stage.Maid:Add(rings[i].Release)
	end
	stage:Each(function(t)
		for i, ring in rings do
			local u = (t * 1.9 + i / #rings) % 1
			local at = stage.Origin
				* CFrame.new(MOUTH + Vector3.new(0, -0.95, -0.3 - 3 * u))
				* CFrame.Angles(math.pi / 2, 0, 0)
			ring.Place(at, 0.3 + 2.6 * u, 0.06, if t <= SCREAMS_AT then 1 else 0.35 + 0.65 * u)
		end
	end)
end

local function itRises(stage: Stage)
	stage:Pose(1, "Screams", { From = 0.3, Speed = 0.8 })
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Sound("SceneFarScream")
	Air.dust(stage, 0.05, Vector3.new(0, 0, 14), 20, { Count = 26, Size = 2.4, Up = 0.7 })
	Bystanders.clear(stage)
	local giant = colossus(stage)
	Props.floats(stage, Vector3.new(0, 0, 0), 14, 30, 5)
	stage:Each(function(t)
		local u = math.clamp(t / (stage.Seconds * 0.94), 0, 1)
		-- Slow, slower, and then the last bit with a push.
		local up = 0.72 * Paint.smooth(u / 0.7) + 0.28 * Paint.over((u - 0.66) / 0.34)
		giant.Pose({ Up = 0.18 + 0.82 * up, Bare = 0 })
	end)
	if stage.Close then
		stage.Maid:Add(Props.trembles(stage, 0.5))
	end
end

local function theSheet(stage: Stage)
	stage:Pose(1, "Admires", { From = 0.15 })
	local looks = (stage.Seconds - 0.17) * EYES_OPEN
	stage:Impact(looks, Impacts.eyes())
	stage:Shake(looks, Vector3.new(0, 0.6, 0), 0.4, 3)
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Grade(Props.Dusk)
	stage:Sound("SceneCloth")
	stage:Sound("ScenePressure", looks)
	Bystanders.clear(stage)
	local giant = colossus(stage)
	stage:Each(function(t)
		local u = t / (stage.Seconds - 0.17) -- the pictures stop the clock for that long
		local opens = math.clamp((u - EYES_OPEN) / 0.1, 0, 1)
		giant.Pose({
			Up = 1,
			Bare = math.clamp((u - 0.04) / 0.66, 0, 1),
			Eyes = opens,
			-- The first thing he sees is his friend, very far down.
			Look = { 0, -1 },
			Lean = 5 * Paint.smooth((u - 0.7) / 0.3),
		})
	end)
end

local function isntHeGreat(stage: Stage)
	stage:Pose(1, "OpensArms", { From = 0.1 })
	stage:Face(1, "Grin")
	stage:Rim(1, Paint.Green, { Side = 1, Width = 0.09 })
	stage:Shake(0.05, Vector3.new(0, 0.4, 0), 0.3, 3)
	stage:Draw(0.05, 0.16, Marks.lines(Paint.Green, { Inner = 1.15, Wide = 0.05, Count = 36 }))
	stage:Grade(Props.Dusk)
	stage:Sound("SceneChoir")
	Air.motes(stage, Vector3.new(0, 4, 0), Vector3.new(14, 9, 10), {
		Color = Paint.Green,
		Glow = true,
		Count = 34,
		Size = 0.1,
		Wind = Vector3.new(0, 3, 0),
	})
	Bystanders.clear(stage)
	local giant = colossus(stage)
	stage:Each(function(t)
		local u = t / stage.Seconds
		-- He bends down behind his friend to get into the picture, and then looks at the other one.
		giant.Pose({
			Up = 1,
			Bare = 1,
			Eyes = if u > 0.42 and u < 0.52 then 0.1 else 1,
			Look = if u < 0.45 then { 0, -1 } else { 0.2, 0.1 },
			Lean = 9,
			Down = 15 + 2 * Paint.over(t / 0.25),
		})
	end)
	if stage.Close then
		Fx.squares(CFrame.lookAlong((stage.Origin * CFrame.new(0, 1, 2)).Position, Vector3.yAxis), 26, 26, Paint.Green)
	end
end

local function handBack(stage: Stage)
	stage:Pose(1, "OpensArms", { From = 0.5, Fade = 0 })
	local giant = colossus(stage)
	stage:Each(function(t)
		local u = math.clamp(t / DUCKS, 0, 1)
		giant.Pose({ Up = 1 - u * u, Bare = 1, Eyes = 1, Look = { 0, -1 }, Down = 17 * (1 - u) })
	end)
end

return {
	["Breath in"] = breathIn,
	["No sound"] = noSound,
	["It rises"] = itRises,
	["The sheet"] = theSheet,
	["Isn't he great"] = isntHeGreat,
	["Hand back"] = handBack,
}
