--!strict
-- Kings: the loser's king, which he throws around in three different scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")

local Kings = {}

-- In the dark colour of whoever lost it, with their light one on it. The caller decides how long it stays.
function Kings.of(stage: ClientTypes.Stage, height: number): Model
	local victim = stage.Cast[2]
	local colors = if victim then victim.Character.Colors else nil
	local king = Pieces.piece("King", height, {
		Color = if colors then Build.rgb(colors.Ink):Lerp(Look.Night, 0.3) else Look.Night,
		Trim = if colors then Build.rgb(colors.Accent) else Look.Amber,
	})
	king.Parent = stage.Folder
	return king
end

return Kings
