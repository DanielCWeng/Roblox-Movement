--!strict
--[[
	A round is decided. The same four shots for both ends: up to the last one nobody can tell which it is. Which one it was is on
	his model already (ShowLamps); until the last shot the lamp still blinks.
]]

local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Impacts = require("./Impacts")
local Lamps = require("../World/Lamps")
local Props = require("./Props")
local Results = require("../World/Results")
local Ride = require("../World/Ride")
local Show = require("../World/Show")
local Spots = require("../World/Spots")

type Stage = ClientTypes.Stage

local DECIDES = 0.05 -- into "Contact": the pictures
local START, REST = 34, 0.72 -- studs before the top where the shot begins; share of it after which the car stands
local TURNS_AT = 0.32 -- seconds into the last shot: the lamp
local KNOWS = 0.1 -- seconds before the lamp in which he has already moved
local FALLS, ROLLS_BACK = 5.2, 1.7 -- seconds for the lap after the top, or for the way back down

-- What the lamps show while nobody knows: the last round still on.
local function open(shows: string): string
	local last = #(shows:gsub("%-", ""))
	return if last == 0 then "R---" else shows:sub(1, last - 1) .. "R" .. shows:sub(last + 1)
end

local function lampsOf(show: Show.Show, won: boolean): string
	return Lamps.read(show.Center.Position) or (if won then "W---" else "L---")
end

local function contact(won: boolean): (Stage) -> ()
	return function(stage)
		stage:Pose(1, "M1_4", { From = 0.24, Speed = 0.1, Fade = 0 })
		Props.everyVictim(stage, if won then "Struck" else "Block", { From = 0.08, Speed = 0.12, Fade = 0 })
		stage:Impact(DECIDES, Impacts.photographs(1, "RightHand"))
		stage:Rim(1, Glitter.Gold, { Side = 1 })
		Props.everyVictim(
			stage,
			if won then "Struck" else "Block",
			{ At = DECIDES, From = 0.12, Speed = 0.12, Fade = 0 }
		)
		stage:Shake(DECIDES, Vector3.new(0.4, 0.2, 0), 0.25, 5)
		stage:Sound("SceneRoll")
		stage:Sound("SceneLight")
		local show = Props.show(stage)
		if not show then
			return
		end
		Show.light(show, 0)
		Lamps.show(show.Results.Lamps, open(lampsOf(show, won)))
		if show.Spots then
			Spots.point(show.Spots, stage.Origin.Position, 1)
		end
	end
end

local function theClimb(stage: Stage)
	stage:Sound("SceneChain")
	local show = Props.show(stage)
	if not show then
		return
	end
	Show.light(show, 0)
	if show.Spots then
		Spots.point(show.Spots, nil)
	end
	stage:Each(function(t)
		-- Slower, slower... and it stands. A last small rock, forwards and back.
		local u = Props.part(t, 0, stage.Seconds * REST)
		local rock = math.sin(Props.part(t, stage.Seconds * REST, stage.Seconds) * math.pi * 2) * 0.35
		local along = Ride.Crest - START * (1 - u) ^ 1.7 + rock
		Ride.put(show.Ride, along)
		Ride.glow(show.Ride, along)
	end)
end

local function theBoard(stage: Stage)
	stage:Sound("SceneFlaps")
	stage:Sound("SceneGroan", 0.2)
	local show = Props.show(stage)
	if not show then
		return
	end
	Results.light(show.Results, 1, "Red")
	local rows = Results.rows(show.Results)
	stage:Each(function(t)
		Results.rank(show.Results, rows, Props.part(t, 0, 0.5), 2)
	end)
end

local function redOrGreen(won: boolean): (Stage) -> ()
	return function(stage)
		stage:Pose(1, "Collar", { From = 0.36, Speed = 0.3, Fade = 0 })
		stage:Pose(1, if won then "PointsUp" else "Shrugs", { At = TURNS_AT - KNOWS, Fade = 0, From = 0.04 })
		if won then
			stage:Face(1, "Grin", TURNS_AT + 0.1)
		end
		stage:Sound(if won then "SceneWon" else "SceneLost", TURNS_AT)
		stage:Impact(TURNS_AT, Impacts.decided(won))
		stage:Rim(1, if won then Glitter.Gold else Glitter.Raspberry, { Side = 1, Width = 0.09 })
		stage:Shake(TURNS_AT, Vector3.new(0, 0.3, 0), 0.3, if won then -4 else 3)
		local show = Props.show(stage)
		if not show then
			return
		end
		local after = lampsOf(show, won)
		local before = open(after)
		Show.light(show, 0)
		Results.light(show.Results, 1, "Red")
		Lamps.show(show.Results.Lamps, before)
		if show.Spots then
			Spots.point(show.Spots, stage.Origin.Position, 0.8)
		end
		stage.SceneMaid:Add(function()
			-- Over the top and once round everything, or all the way back down.
			Ride.put(show.Ride, Ride.Crest)
			if won then
				Ride.roll(show.Ride, Ride.Long, FALLS, function(t)
					return t ^ 1.35
				end)
			else
				Ride.roll(show.Ride, 0, ROLLS_BACK, function(t)
					return t * t
				end)
			end
		end)
		local told = false
		stage:Each(function(t)
			if t >= TURNS_AT and not told then
				told = true
				local number = #(after:gsub("%-", ""))
				Results.say(show.Results, `ROUND {number}  {if won then "WON" else "LOST"}`)
				Lamps.show(show.Results.Lamps, after)
				Show.light(show, 1)
				Results.light(show.Results, 1, if won then "Green" else "Red")
				Show.cheer(show, if won then 1.8 else 0.3, if won then 8 else 1)
				if won then
					for side = -1, 1, 2 do
						local at = stage.Origin
							* CFrame.new(7 * side, 0, 4)
							* CFrame.Angles(math.pi / 2, 0, -0.2 * side)
						Glitter.confetti(at, 24, 38, 0.4)
					end
				end
			end
		end)
	end
end

local function round(won: boolean): { [string]: (Stage) -> () }
	return {
		Contact = contact(won),
		["The climb"] = theClimb,
		["The board"] = theBoard,
		["Red or green"] = redOrGreen(won),
	}
end

return { Won = round(true), Lost = round(false) }
