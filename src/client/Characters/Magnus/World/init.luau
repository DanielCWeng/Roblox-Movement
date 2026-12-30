--!strict
-- The Endgame: a bare board, the hill of what he has taken, and what its rules look like. Staging: docs/v3/scenes/magnus.md

local Board = require("@self/Board")
local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Hanging = require("@self/Hanging")
local Outside = require("@self/Outside")
local Sets = require("@self/Sets")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")
local Tower = require("@self/Tower")

type Maid = ClientTypes.Maid
type Endgame = { Board: Board.Board, Tower: Tower.Tower?, Maid: Maid, Center: CFrame }

local BEHIND = 104 -- studs from the middle to the hill, behind him
local ASIDE = math.rad(52) -- in a clash: how far round from there
local FALL_SECONDS = 0.6

local World = {}

local all: { [Instance]: Endgame } = {}

local function build(folder: Folder, center: CFrame, maid: Maid)
	local board = Board.build(folder, center, maid)
	local endgame: Endgame = { Board = board, Tower = nil, Maid = maid, Center = center }
	all[folder] = endgame
	maid:Add(function()
		all[folder] = nil
	end)
	endgame.Tower = Tower.build(folder, center * CFrame.new(0, 0, BEHIND), maid, 1.2)
end

-- The hill of the room somebody is in; the scene lets it come up.
function World.tower(at: Vector3): Tower.Tower?
	for _, endgame in all do
		if (endgame.Center.Position - at).Magnitude < 100 then
			return endgame.Tower
		end
	end
	return nil
end

World.Build = build

World.Lighting = {
	Ambient = Color3.fromRGB(176, 168, 156),
	OutdoorAmbient = Color3.fromRGB(176, 168, 156),
	Brightness = 2,
	ClockTime = 12.5, -- high enough that no camera meets its reflection in the marble
	GeographicLatitude = -11, -- and over the board, onto the hill
	EnvironmentDiffuseScale = 0.1,
	EnvironmentSpecularScale = 0.1,
	Atmosphere = false,
	Bloom = { Intensity = 0.25, Size = 18, Threshold = 1.6 },
	ColorCorrection = { Contrast = 0.05, Saturation = -0.12 },
}

World.Cues = {
	Next = function(_: CFrame, folder: Folder, data: { [string]: any })
		local body, endgame = Bodies.get(data.Fighter), all[folder]
		if body and endgame then
			Hanging.warn(body, data.Slot, data.Seconds, endgame.Maid)
		end
	end,
	Taken = function(origin: CFrame, folder: Folder, data: { [string]: any })
		local body, endgame = Bodies.get(data.Fighter), all[folder]
		if body then
			local tower = endgame and endgame.Tower
			Hanging.taken(body, data.Slot, if tower then Tower.top(tower) else origin.Position + Vector3.new(0, 40, 90))
		end
	end,
	Back = function(_: CFrame, _: Folder, data: { [string]: any })
		local body = Bodies.get(data.Fighter)
		if body then
			Hanging.back(body, data.Slot)
		end
	end,
	Floor = function(origin: CFrame, folder: Folder, data: { [string]: any })
		local endgame = all[folder]
		if endgame then
			Board.shrink(endgame.Board, data.Radius)
			Sounds.play("WorldFloor", origin.Position, { Character = "Magnus" })
		end
	end,
}

World.Shell = Outside.build

World.Break = function(folder: Folder)
	local endgame = all[folder]
	if endgame then
		endgame.Board.Gone = true -- no square is falling on its own any more
		Timeline.add(FALL_SECONDS, function(t)
			if all[folder] ~= endgame then
				return
			end
			Board.fall(endgame.Board, t * FALL_SECONDS)
			if endgame.Tower then
				Tower.fall(endgame.Tower, t * FALL_SECONDS)
			end
		end)
	end
end

-- His half of a clash: his squares end at a straight edge, and the hill stands at the end of them.
World.Side = function(folder: Folder, center: CFrame, side: number, maid: Maid): (number) -> ()
	local board = Board.build(folder, center, maid, side)
	-- Beside the seam and not straight behind him: the scene of the clash looks along it, towards -x.
	local turned = center * CFrame.Angles(0, if side < 0 then math.pi + ASIDE else -ASIDE, 0)
	task.spawn(function()
		Tower.build(folder, turned * CFrame.new(0, 0, BEHIND - 14), maid, 0.9, { Simple = true })
	end)
	return function(seam)
		Board.cut(board, side, seam)
	end
end

World.Sets = Sets

return World
