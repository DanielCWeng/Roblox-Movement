--!strict
--[[
	Still Leading, shot by shot: last on the table, and then somebody counts again. docs/v3/scenes/niemann.md
	It plays on the map, so the stage, the board and the stars are only there for the scene.
]]

local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Glitter = require("../Glitter")
local Impacts = require("./Impacts")
local Quality = require("../../../Fx/Quality")
local Results = require("../World/Results")
local Sky = require("../World/Sky")

type Stage = ClientTypes.Stage

local LAUGHS_FROM, LAUGHS = 0.1, 0.62 -- into his pose, and how fast: his head is up when the shot ends
local COUNTED_AT = 0.72 -- share of "Recount"
local DRAWN_AT, JOINED_AT = 0.8, 0.95 -- seconds into "The stars line up": the last line, and the crown is his

local function noRest() end

local function isSimple(): boolean
	return Quality.limits().Detail < 0.6
end

local function folder(stage: Stage, name: string): Folder
	local made = Instance.new("Folder")
	made.Name = name
	made.Parent = stage.Folder
	stage.Maid:Add(made)
	return made
end

-- What the shot is played in front of; nil for whoever only watches from outside.
local function board(stage: Stage): (Results.Results?, Sky.Sky?)
	stage:World("Stage")
	if not stage.Close then
		return nil, nil
	end
	return Results.new(folder(stage, "Board"), stage.Origin, isSimple(), nil, noRest),
		Sky.new(folder(stage, "Sky"), stage.Origin, isSimple(), nil, noRest)
end

-- Hands on his knees, and over him a board as big as a house with his name in the last row. The shoulders start to move.
local function lastPlace(stage: Stage)
	stage:Pose(1, "LaughsQuietly", { From = LAUGHS_FROM, Speed = LAUGHS })
	stage:Rim(1, Glitter.Raspberry, { Side = -1 })
	stage:Sound("SceneDark", 0.05)
	stage:Sound("SceneGroan", 0.2)
	local results = board(stage)
	if results then
		Results.say(results, "RESULTS")
		Results.light(results, 0.75, "Red")
	end
end

-- Nobody touches it. Row by row, faster and faster, last to first.
local function recount(stage: Stage)
	local counted = stage.Seconds * COUNTED_AT
	stage:Pose(1, "Shrugs", { Speed = 0.6 })
	stage:Rim(1, Glitter.Gold, { Side = 1 })
	stage:Sound("SceneFlaps")
	stage:Sound("SceneFlaps", counted * 0.5)
	stage:Shake(counted, Vector3.new(0, 0.35, 0), 0.25, 3)
	stage:Sound("SceneDing", counted + 0.03)
	local results = board(stage)
	if not results then
		return
	end
	Results.say(results, "RECOUNT")
	local rows = Results.rows(results)
	stage:Once(counted, function()
		Results.say(results, "STILL LEADING")
		Results.light(results, 1, "Green")
	end)
	stage:Each(function(t)
		local climbed = math.min(rows - 1, (t / counted) ^ 1.7 * (rows - 1))
		local whole = math.floor(climbed)
		Results.rank(results, rows - whole, if whole == rows - 1 then 1 else 0.5 + (climbed - whole) / 2)
	end)
end

-- The stars slide together over the board. For a moment it is quiet; then it is a crown, and it is his.
local function theStarsLineUp(stage: Stage)
	stage:Pose(1, "Welcomes", { From = 0.1, Speed = 0.8 })
	stage:Sound("SceneStars")
	stage:Swell(0.1, JOINED_AT - 0.08)
	stage:Impact(JOINED_AT, Impacts.crowned())
	stage:Blow("SceneBand", JOINED_AT)
	stage:Shake(JOINED_AT, Vector3.new(0, 0.7, 0), 0.5, 4)
	stage:Rim(1, Glitter.Gold, { Side = 1, Width = 0.09 })
	local results, sky = board(stage)
	if not (results and sky) then
		return
	end
	Results.say(results, "STILL LEADING")
	Results.rank(results, 1)
	Results.light(results, 1, "Green")
	stage:Each(function(t)
		Sky.crown(sky, t / DRAWN_AT)
	end)
	stage:Once(JOINED_AT, function()
		local own = stage.Cast[1]
		if own then
			Costume.Awaken(own)
		end
		Glitter.confetti(stage.Origin * CFrame.new(0, 1, 0) * CFrame.Angles(math.pi / 2, 0, 0), 30, 34, 0.8)
		for side = -1, 1, 2 do
			Glitter.flashbulb((stage.Origin * CFrame.new(9 * side, 5, 6)).Position, 3)
		end
	end)
end

-- For whoever watches from the street it is only this: a man among gold paper.
local function handBack(stage: Stage)
	stage:Pose(1, "Runway")
	local own = stage.Cast[1]
	if own then
		local floor = own.Root.Position - Vector3.new(0, 2.8, 0)
		Glitter.confetti(CFrame.new(floor) * CFrame.Angles(math.pi / 2, 0, 0), 24, 30, 0.8)
		Fx.ring(Fx.down(floor), 16, 0.45, Glitter.Gold)
	end
end

return {
	["Last place"] = lastPlace,
	Recount = recount,
	["The stars line up"] = theStarsLineUp,
	["Hand back"] = handBack,
}
