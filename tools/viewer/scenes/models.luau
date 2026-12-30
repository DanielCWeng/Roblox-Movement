--[[
	Models that nothing on the map shows by itself, for `viewer model <name>`: which function builds them.
	call = "<ModuleScript>.<function>", args = Luau code for its arguments. Anything already in Workspace needs no entry.
]]
local WHITE = "{ Color = Color3.fromRGB(242, 232, 213) }"
local BLACK = "{ Color = Color3.fromRGB(30, 27, 34) }"

local models = {}
for _, kind in { "Pawn", "Knight", "Bishop", "Rook", "Queen", "King" } do
	models[kind] = { call = "Pieces.piece", args = `"{kind}", 4, {WHITE}` }
	models["Black" .. kind] = { call = "Pieces.piece", args = `"{kind}", 4, {BLACK}` }
end
for kind, color in
	{
		Clock = "107, 68, 48",
		FoldingBoard = "107, 68, 48",
		Board = "107, 68, 48",
		Chair = "74, 46, 36",
		Briefcase = "122, 82, 52",
		Headphones = "43, 30, 74",
		Microphone = "30, 27, 34",
		Lamp = "47, 93, 80",
		Whistle = "217, 164, 65",
		Can = "126, 178, 206",
	}
do
	models[kind] = { call = "Pieces.prop", args = `"{kind}", 3, \{ Color = Color3.fromRGB({color}) }` }
end
return models
