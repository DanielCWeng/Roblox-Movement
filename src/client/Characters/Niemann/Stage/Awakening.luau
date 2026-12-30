--!strict
-- Still Leading, shot by shot: three lamps red, and then somebody counts again. docs/v3/scenes/niemann.md

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Impacts = require("./Impacts")
local Lamps = require("../World/Lamps")
local Props = require("./Props")
local Results = require("../World/Results")
local Ride = require("../World/Ride")
local Show = require("../World/Show")
local Sky = require("../World/Sky")
local Spots = require("../World/Spots")
local Tent = require("../World/Tent")

type Stage = ClientTypes.Stage

local LAMP_AT = 0.16
local GRINS_AT = 0.42
local CROWN_AT = 0.66 -- share of "The stars line up"
local TINT = "Awakening"

local function darken(stage: Stage, look: { [string]: any }?, seconds: number)
	if stage.Close then
		Fx.tint(TINT, look, seconds)
		if not stage.Memory.Darkened then
			stage.Memory.Darkened = true
			stage.SceneMaid:Add(function()
				Fx.tint(TINT, nil, 0.2)
			end)
		end
	end
end

local function lastLamp(stage: Stage)
	stage:Pose(1, "Beaten")
	Props.everyVictim(stage, "Stand")
	stage:Sound("SceneDark", LAMP_AT)
	stage:Shake(LAMP_AT, Vector3.new(0, 0.3, 0), 0.3, 3)
	stage:Rim(1, Glitter.Raspberry, { Side = -1, At = LAMP_AT })
	local show = Props.show(stage)
	if not show then
		return
	end
	local after = Lamps.read(show.Center.Position) or "LLLL"
	Lamps.show(show.Results.Lamps, after:sub(1, -2) .. "R")
	Show.light(show, 1)
	if show.Spots then
		Spots.point(show.Spots, stage.Origin.Position, 0.6)
	end
	local dark = false
	stage:Each(function(t)
		if t >= LAMP_AT and not dark then
			dark = true
			Lamps.show(show.Results.Lamps, after)
			Show.light(show, 0)
			darken(stage, { Brightness = -0.06, Contrast = 0.1 }, 0.2)
		end
	end)
end

local function alone(stage: Stage)
	stage:Pose(1, "LaughsQuietly")
	stage:Rim(1, Glitter.Raspberry, { Side = -1 })
	stage:Impact(GRINS_AT, Impacts.grin())
	stage:Focus(6, 3, 0.4)
	darken(stage, { Brightness = -0.16, Contrast = 0.24, Saturation = -0.3 }, 0.1)
	local show = Props.show(stage)
	if show then
		Show.light(show, 0)
		if show.Spots then
			Spots.point(show.Spots, stage.Origin.Position, 0.5)
		end
	end
end

-- Nobody touches it. Row by row, faster and faster, last to first.
local function recount(stage: Stage)
	stage:Sound("SceneFlaps")
	stage:Sound("SceneFlaps", stage.Seconds * 0.45)
	stage:Shake(stage.Seconds * 0.82, Vector3.new(0, 0.35, 0), 0.25, 3)
	stage:Sound("SceneDing", stage.Seconds * 0.86)
	darken(stage, nil, 0.1)
	local show = Props.show(stage)
	if not show then
		return
	end
	Show.light(show, 0)
	Results.light(show.Results, 1)
	Results.say(show.Results, "RECOUNT")
	if show.Spots then
		Spots.point(show.Spots, nil)
	end
	local rows = Results.rows(show.Results)
	local arrived = false
	stage:Each(function(t)
		local climbed = math.min(rows - 1, (t / (stage.Seconds * 0.82)) ^ 1.7 * (rows - 1))
		local whole = math.floor(climbed)
		Results.rank(show.Results, rows - whole, if whole == rows - 1 then 1 else 0.5 + (climbed - whole) / 2)
		if whole == rows - 1 and not arrived then
			arrived = true
			Results.say(show.Results, "STILL LEADING")
			Results.light(show.Results, 1, "Green")
			Show.cheer(show, 1.5, 6)
		end
	end)
end

local function theStarsLineUp(stage: Stage)
	stage:Pose(1, "Welcomes", { From = 0.1 })
	Props.everyVictim(stage, "LookUp")
	stage:Sound("SceneStars")
	local seconds = stage.Seconds - 0.2 -- the pictures stop the clock for that long
	local joined = seconds * CROWN_AT
	stage:Impact(joined, Impacts.crowned())
	stage:Shake(joined, Vector3.new(0, 0.7, 0), 0.5, 4)
	stage:Rim(1, Glitter.Gold, { Side = 1, Width = 0.09 })
	darken(stage, nil, 0.1)
	local show = Props.show(stage)
	if not show then
		return
	end
	stage.Memory.Lamps = Lamps.read(show.Center.Position)
	Show.light(show, 1)
	Results.say(show.Results, "STILL LEADING")
	Results.rank(show.Results, 1)
	Results.light(show.Results, 1, "Green")
	if show.Spots then
		Spots.point(show.Spots, stage.Origin.Position, 1)
	end
	Show.cheer(show, 2, 8)
	stage.SceneMaid:Add(function()
		Sky.crown(show.Sky, 0)
	end)
	local own, dressed = stage.Cast[1], false
	stage:Each(function(t)
		Sky.crown(show.Sky, t / (seconds * 0.62))
		Ride.put(show.Ride, Ride.Crest + 190 * (t / seconds) ^ 1.4)
		if own and stage.Close and not dressed and t >= joined then
			dressed = true
			Costume.Awaken(own)
			Glitter.confetti(stage.Origin * CFrame.new(0, 1, 0) * CFrame.Angles(math.pi / 2, 0, 0), 30, 34, 0.8)
		end
	end)
end

local TENT_AT = CFrame.new(0, 0, 42)

-- He walks. Behind him the tent falls open, and it is an ordinary afternoon.
local function out(stage: Stage)
	stage:Pose(1, "Runway")
	stage:Sound("SceneTent", 0.05)
	stage:Rim(1, Glitter.Gold, { Side = 1, Width = 0.09 })
	stage:Shake(0.45, Vector3.new(0, 0.3, 0), 0.4, 2)
	stage:Grade({ Contrast = 0.12, Brightness = -0.05, TintColor = Color3.fromRGB(255, 236, 206) })
	Air.dust(stage, 0.4, Vector3.new(0, 0, 34), 22, { Count = 20, Size = 2 })
	darken(stage, nil, 0.05)
	stage:World("Field")
	local own = stage.Cast[1]
	if own and stage.Close then
		Costume.Awaken(own)
	end
	if not stage.Close then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Tent"
	folder.Parent = stage.Folder
	stage.Maid:Add(folder)
	local tent = Tent.new(folder, 24, false, 4)
	Tent.tell(tent, stage.Memory.Lamps or "LLLL", true)
	Tent.say(tent, "STILL LEADING")
	local at = stage.Origin * TENT_AT
	local thrown = 0
	stage:Each(function(t)
		tent.Draw(at, 1 - Props.part(t, 0.08, 0.62))
		if thrown < 3 and t > 0.06 + thrown * 0.16 then
			thrown += 1
			for side = -1, 1, 2 do
				local from = at * CFrame.new(side * 9, 8, -14) * CFrame.Angles(math.rad(62), 0, -0.35 * side)
				Glitter.confetti(from, 24, 46, 0.6)
			end
		end
	end)
end

return {
	["Last lamp"] = lastLamp,
	Alone = alone,
	Recount = recount,
	["The stars line up"] = theStarsLineUp,
	Out = out,
}
