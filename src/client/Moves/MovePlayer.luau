--!strict
--[[
	MovePlayer: turns what the server says about moves into poses, effects and sounds, for every body. Owner: CORE_KIT.
	For each phase of a move it plays, if they exist, the pose `<MoveId>` and the effects `<MoveId>`, `<MoveId>Hit` and
	`<MoveId>End` of the character's plug-in; Cast.Show calls any other effect by name.
]]

local MovePlayer = {}

-- For the move list and tests: play a move on a mannequin, without a server.
function MovePlayer.preview(_model: Model, _character: string, _moveId: string) end

return MovePlayer
