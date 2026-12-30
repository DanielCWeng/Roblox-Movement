--!strict
-- The Big King, shot by shot. docs/v3/scenes/witty.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Colossus = require("./Colossus")
local Glow = require("../Glow")
local Impacts = require("./Impacts")
local Marks = require("../../../Scenes/Marks")
local Paint = require("../Paint")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local MOUTH = Vector3.new(0, 4.7, -0.9)
local SCREAMS_AT = 0.64 -- seconds
local EYES_OPEN = 0.7 -- seconds into the last shot; the short version has less time
local EYES_OPEN_SHORT = 0.5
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

-- Everything loose goes in at his mouth. Then he screams at the top of his lungs, and nobody hears it.
local function noSound(stage: Stage)
	stage:Pose(1, "BreathesIn", { Speed = 0.6 / SCREAMS_AT })
	stage:Pose(1, "Screams", { At = SCREAMS_AT, From = 0.05, Fade = 0 })
	stage:Rim(1, Paint.Green, { Side = 1 })
	stage:Grade({ Brightness = -0.1, Contrast = 0.2, Saturation = -0.6, TintColor = Color3.fromRGB(196, 220, 236) })
	stage:Shake(SCREAMS_AT, Vector3.new(0.12, 0.12, 0), 0.6, 5)
	stage:Draw(SCREAMS_AT - 0.16, 0.16, Marks.lines(Paint.Bone, { Inner = 1, Wide = 0.03, Count = 30 }))
	stage:Sound("SceneInhale")
	stage:Swell(0.1, SCREAMS_AT - 0.02)
	local random = Random.new(9)
	local bits = {}
	for i = 1, 34 do
		local turn = random:NextNumber(-2.4, 2.4)
		bits[i] = {
			Part = Props.scrap(stage, i),
			From = Vector3.new(math.sin(turn) * 9, random:NextNumber(0.2, 6), -math.cos(turn) * 9 - 1),
			Born = random:NextNumber(-0.1, SCREAMS_AT * 0.55),
		}
	end
	stage:Each(function(t)
		for i, one in bits do
			local u = math.clamp((t - one.Born) / 0.34, 0, 1)
			local at = one.From:Lerp(MOUTH, u * u)
			one.Part.CFrame = stage.Origin * CFrame.new(at) * CFrame.Angles(t * 9 + i, i, t * 7)
			one.Part.Transparency = if u <= 0 or u >= 1 then 1 else 0
		end
	end)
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
			local u = (math.max(0, t - SCREAMS_AT) * 1.6 + i / #rings) % 1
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
	stage:Sound("ScenePressure", 0.1)
	Air.dust(stage, 0.05, Vector3.new(0, 0, 14), 20, { Count = 26, Size = 2.4, Up = 0.7 })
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

-- The sheet slides off, two eyes open, and the first thing they see is his friend, very far down. And then he shows him to us.
local function isntHeGreat(stage: Stage)
	local opens = if stage.Short then EYES_OPEN_SHORT else EYES_OPEN
	stage:Pose(1, "Admires", { From = 0.15 })
	stage:Pose(1, "OpensArms", { At = opens + 0.01, From = 0.1, Fade = 0 })
	stage:Face(1, "Grin", opens)
	stage:Impact(opens, Impacts.eyes())
	stage:Shake(opens, Vector3.new(0, 0.6, 0), 0.4, 3)
	stage:Rim(1, Paint.Green, { Side = 1, Width = 0.09 })
	stage:Grade(Props.Dusk)
	stage:Sound("SceneCloth")
	stage:Swell(0.05, opens - 0.1)
	stage:Blow("ScenePressure", opens)
	stage:Sound("SceneChoir", opens + 0.05)
	Air.motes(stage, Vector3.new(0, 4, 0), Vector3.new(14, 9, 10), {
		Color = Paint.Green,
		Glow = true,
		Count = 34,
		Size = 0.1,
		Wind = Vector3.new(0, 3, 0),
		At = opens,
	})
	local giant = colossus(stage)
	stage:Each(function(t)
		local since = t - opens
		if since < 0 then
			giant.Pose({
				Up = 1,
				Bare = math.clamp(t / (opens * 0.86), 0, 1),
				Eyes = 0,
				Look = { 0, -1 },
				Lean = 5 * Paint.smooth(t / opens),
			})
			return
		end
		stage:Place(1, CFrame.identity)
		-- He bends down behind his friend to get into the picture, and then looks at the other one.
		giant.Pose({
			Up = 1,
			Bare = 1,
			Eyes = if since > 0.3 and since < 0.36 then 0.1 else 1,
			Look = if since < 0.33 then { 0, -1 } else { 0.2, 0.1 },
			Lean = 9,
			Down = 15 + 2 * Paint.over(since / 0.25),
		})
	end)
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
	["No sound"] = noSound,
	["It rises"] = itRises,
	["Isn't he great"] = isntHeGreat,
	["Hand back"] = handBack,
}
