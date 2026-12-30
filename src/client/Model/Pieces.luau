--!strict
--[[
	Pieces: chess pieces, clocks, boards and other props built from parts. Owner: CORE_KIT.
	One set of outlines for the whole game, so that every rook anywhere is the same rook. Shapes: docs/v3/ART.md, section 4.
]]

local Pieces = {}

export type Look = { Color: Color3, Trim: Color3?, Material: Enum.Material?, Detail: number? }

-- kind: Pawn, Knight, Bishop, Rook, Queen, King. height in studs. One root part named Root, everything welded to it.
function Pieces.piece(_kind: string, _height: number, _look: Look): Model
	return Instance.new("Model")
end

-- kind: Clock, FoldingBoard, Chair, Briefcase, Headphones, Microphone, Lamp, Whistle, Can, Board.
function Pieces.prop(_kind: string, _size: number, _look: Look): Model
	return Instance.new("Model")
end

return Pieces
