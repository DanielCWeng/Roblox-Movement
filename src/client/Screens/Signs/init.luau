--!strict
--[[
	Signs: the drawings on every button of the interface, made of squares like everything else here. No picture is loaded.

	A drawing is twelve rows of twelve letters:
		.  nothing        o  paper        x  the character's main colour        +  the accent colour
	Same look as the pieces on a chessboard diagram: one clear outline, readable at 24 pixels.
]]

local SETS: { [string]: { [string]: string } } = {
	Buttons = require("@self/Buttons"),
	Pad = require("@self/Pad"),
	Heads = require("@self/Heads"),
	Pieces = require("@self/Pieces"),
	Statuses = require("@self/Statuses"),
	Dummy = require("@self/Dummy"),
	Anna = require("@self/Anna"),
	Botez = require("@self/Botez"),
	Fischer = require("@self/Fischer"),
	Gotham = require("@self/Gotham"),
	Gukesh = require("@self/Gukesh"),
	Hikaru = require("@self/Hikaru"),
	Magnus = require("@self/Magnus"),
	Niemann = require("@self/Niemann"),
	Pigeon = require("@self/Pigeon"),
	Polgar = require("@self/Polgar"),
	Tal = require("@self/Tal"),
	Witty = require("@self/Witty"),
}

export type Block = { X: number, Y: number, Width: number, Height: number, Ink: string }

local Signs = {}

Signs.Cells = 12
Signs.Sets = SETS

local cut: { [string]: { Block } } = {}

-- The fewest blocks that make up a drawing, greedily: along the row first, then down.
function Signs.blocks(drawing: string): { Block }
	if cut[drawing] then
		return cut[drawing]
	end
	local rows = string.split(drawing, "\n")
	local done: { [number]: boolean } = {}
	local blocks: { Block } = {}
	local function at(x: number, y: number): string
		return if x > Signs.Cells or y > #rows or done[y * 100 + x] then "." else string.sub(rows[y], x, x)
	end
	for y = 1, #rows do
		for x = 1, Signs.Cells do
			local ink = at(x, y)
			if ink == "." then
				continue
			end
			local width = 1
			while at(x + width, y) == ink do
				width += 1
			end
			local height = 1
			local whole = true
			while whole do
				for i = 0, width - 1 do
					whole = whole and at(x + i, y + height) == ink
				end
				height += if whole then 1 else 0
			end
			for down = 0, height - 1 do
				for along = 0, width - 1 do
					done[(y + down) * 100 + x + along] = true
				end
			end
			table.insert(blocks, { X = x - 1, Y = y - 1, Width = width, Height = height, Ink = ink })
		end
	end
	cut[drawing] = blocks
	return blocks
end

function Signs.find(set: string, name: string): string?
	return SETS[set] and SETS[set][name]
end

function Signs.button(name: string): string
	return SETS.Buttons[name] or SETS.Pieces[name] or SETS.Buttons.Question
end

-- What a character is known by: on the shelf, in lists, on name plates.
function Signs.emblem(character: string): string
	return SETS.Heads[character] or SETS.Pieces.Pawn
end

-- A move without a drawing of its own shows that of the move it comes from.
function Signs.move(character: any, id: string): string
	local set = SETS[character.Id] or {}
	if set[id] then
		return set[id]
	end
	for parent, move in character.Moves do
		local into = move.With
		if
			set[parent]
			and (
				move.Air == id
				or (move.Again and move.Again.Move == id)
				or (into and (into.M1 == id or into.Jump == id))
			)
		then
			return set[parent]
		end
	end
	return Signs.emblem(character.Id)
end

function Signs.status(id: string): string
	return SETS.Statuses[id] or SETS.Buttons.Warning
end

return Signs
