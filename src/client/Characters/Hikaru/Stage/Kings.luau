--!strict
-- Kings: the loser's king, which he throws around in three different scenes.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")

local Kings = {}

-- In the colour of whoever lost it, a little lighter: most of his pictures are dark. The caller decides how long it stays.
function Kings.of(stage: ClientTypes.Stage, height: number): Model
	local victim = stage.Cast[2]
	local colors = if victim then victim.Character.Colors else nil
	local king = Pieces.piece("King", height, {
		Color = if colors then Build.rgb(colors.Main):Lerp(Look.Paper, 0.2) else Look.Night,
		Trim = if colors then Build.rgb(colors.Accent) else Look.Amber,
	})
	king.Parent = stage.Folder
	return king
end

return Kings
