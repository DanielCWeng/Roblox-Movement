--[[
	viewer plan [--out plan.png]    the town from above as somebody sees it who wants to fight there: how wide every way is,
	what is in the way, and the numbers of lib/Ground. --tries 3000 places; --project <folder> looks at another checkout.
]]
local Ground = require("../lib/Ground")
local Png = require("../lib/Png")
local Stage = require("../lib/Stage")

local SCALE = 4 -- pixels to a stud
-- From narrow to wide: red, orange, yellow, then greens.
local WAYS = {
	[0] = { 196, 60, 48 },
	[14] = { 226, 128, 60 },
	[20] = { 238, 200, 92 },
	[28] = { 190, 206, 120 },
	[36] = { 140, 184, 124 },
	[44] = { 104, 160, 122 },
}
local COLORS = {
	[Ground.Raised] = { 160, 146, 190 },
	[Ground.Pit] = { 24, 24, 34 },
	[Ground.Prop] = { 214, 30, 90 },
	[Ground.Wall] = { 70, 56, 48 },
}
local SPAWN = { 255, 255, 255 }

return function(args: any)
	local options = args:stage()
	options.players = {}
	local stage = Stage.new(options)
	stage:advance(0.5)
	local plan = stage:module("server", "Shared.Config").Place
	local ground = Ground.read(stage.server:service("Workspace").Place, plan.Table.HalfSize)
	local board = plan.Board.Squares * plan.Board.SquareSize / 2 + plan.Board.FrameWidth
	print(Ground.describe(ground:measure(args:number("tries", 3000), plan.Spawns, board)))

	local widths, wide = ground:widths(), ground.Wide
	local size = wide * SCALE
	local pixels = buffer.create(size * size * 3)
	local function paint(x: number, y: number, color: { number })
		if x >= 0 and y >= 0 and x < size and y < size then
			for i = 1, 3 do
				buffer.writeu8(pixels, (y * size + x) * 3 + i - 1, color[i])
			end
		end
	end
	for cell = 0, ground.Count - 1 do
		local kind = buffer.readu8(ground.Kind, cell)
		local color = COLORS[kind] or WAYS[widths[cell] or 0]
		local x, z = cell % wide, cell // wide
		-- A line every fifty studs.
		local shade = if (x - ground.Half) % 50 == 0 or (z - ground.Half) % 50 == 0 then 0.88 else 1
		for dx = 0, SCALE - 1 do
			for dy = 0, SCALE - 1 do
				paint(x * SCALE + dx, z * SCALE + dy, { color[1] * shade, color[2] * shade, color[3] * shade })
			end
		end
	end
	for _, spawn in plan.Spawns do
		for dx = -8, 8 do
			for dy = -8, 8 do
				if dx * dx + dy * dy <= 64 then
					paint((spawn[1] + ground.Half) * SCALE + dx, (spawn[2] + ground.Half) * SCALE + dy, SPAWN)
				end
			end
		end
	end
	local path = args:text("out", "out/plan.png")
	Png.write(path, pixels, size, size)
	print(`wrote {path}`)
end
