--[[
	The interface where it is only arithmetic and words: drawings, sizes, the touch buttons, the frame bar. What needs a
	running client is in tests/live/screens.live.luau.
]]

local fs = require("@lune/fs")

local Config = require("../../src/shared/Config")
local FrameSums = require("../../src/client/Screens/Shared/FrameSums")
local Shape = require("../../src/client/Screens/Kit/Shape")
local Signs = require("../../src/client/Screens/Signs")
local TouchPlan = require("../../src/client/Screens/Shared/TouchPlan")
local Words = require("../../src/client/Screens/Words")

local FINGER = 48 -- real pixels
-- Nobody is told about these: they are over before one could read it.
local SILENT = { Dead = true, Hitstop = true, NotDown = true }

local function screen(width: number, height: number, device: string, change: { [string]: any }?): any
	local all = {
		Width = width,
		Height = height,
		SafeWidth = width,
		SafeHeight = height,
		BarHeight = 58,
		Device = device,
		Far = false,
	}
	for name, value in change or {} do
		all[name] = value
	end
	return Shape.of(all :: any)
end

return function(T)
	T.describe("Signs", function()
		for set, drawings in Signs.Sets do
			T.it(`{set}: twelve rows of twelve, and the blocks paint exactly that`, function()
				for name, drawing in drawings do
					local rows = string.split(drawing, "\n")
					T.eq(#rows, Signs.Cells, `rows of {name}`)
					local painted = {}
					for _, block in Signs.blocks(drawing) do
						for y = block.Y, block.Y + block.Height - 1 do
							for x = block.X, block.X + block.Width - 1 do
								local key = (y + 1) * 100 + x + 1 -- blocks count from 0
								T.falsy(painted[key], `{name} paints a square twice`)
								painted[key] = block.Ink
							end
						end
					end
					for y, row in rows do
						T.eq(#row, Signs.Cells, `row {y} of {name}`)
						for x = 1, #row do
							local letter = string.sub(row, x, x)
							T.truthy(string.find(".ox+", letter, 1, true), `{name} has a "{letter}"`)
							T.eq(painted[y * 100 + x] ~= nil, letter ~= ".", `{name} at {x}, {y}`)
						end
					end
				end
			end)
		end
	end)

	T.describe("Words", function()
		T.it("every reason a press can be refused for has a sentence", function()
			for _, file in fs.readDir("src/shared/Core") do
				local source = fs.readFile(`src/shared/Core/{file}`)
				for reason in string.gmatch(source, 'return false, "(%a+)"') do
					T.truthy(SILENT[reason] or Words.Refused[reason], `{reason} in {file}`)
				end
			end
		end)
		T.it("every status and every thing one can be paid for has a name", function()
			for id in Config.Fight.Statuses do
				T.truthy(Words.Status[id], id)
				T.truthy(Signs.find("Statuses", id), `drawing of {id}`)
			end
			for reason in Config.Game.Pawns do
				T.truthy(Words.Reasons[reason], reason)
			end
		end)
		T.it("every step of the lesson has its line, its key and its help", function()
			for _, step in Config.Game.Tutorial.Steps do
				T.truthy(Words.LessonSteps[step.Id], step.Id)
				T.truthy(Words.LessonHelp[step.Id], step.Id)
			end
		end)
		T.it("every kind of goods has a shelf", function()
			local shelves = {}
			for _, tab in Words.ShopTabs do
				shelves[tab.Kind] = true
			end
			for _, good in Config.Goods do
				T.truthy(shelves[good.Kind], good.Kind)
			end
		end)
	end)

	T.describe("Shape", function()
		T.it("knows a phone, a phone held upright, a tablet and a TV", function()
			local phone = screen(844, 390, "Touch")
			T.eq(phone.Compact, true)
			T.eq(phone.Portrait, false)
			T.eq(phone.Factor, 1)
			T.eq(phone.Height, 390)
			local upright = screen(390, 844, "Touch")
			T.eq(upright.Portrait, true)
			T.eq(upright.Compact, true)
			local tablet = screen(1024, 768, "Touch")
			T.eq(tablet.Compact, false)
			local tv = screen(1920, 1080, "Gamepad", { Far = true })
			T.eq(tv.Factor, 1.5)
			T.near(tv.Width * tv.Factor, 1920 * 0.9, 2, "five per cent on each side stay free")
			T.eq(tv.Top, 0)
		end)
		T.it("the same screen has the same id, another device another one", function()
			T.eq(screen(1280, 720, "Mouse").Id, screen(1280, 720, "Mouse").Id)
			T.truthy(screen(1280, 720, "Mouse").Id ~= screen(1280, 720, "Gamepad").Id)
		end)
	end)

	T.describe("TouchPlan", function()
		local SIZES = { { 844, 390 }, { 667, 375 }, { 390, 844 }, { 360, 740 }, { 1024, 768 }, { 768, 1024 } }
		for _, size in SIZES do
			T.it(`{size[1]}x{size[2]}: no button lies on another, outside, or is too small for a finger`, function()
				local shape = screen(size[1], size[2], "Touch")
				local spots = TouchPlan.spots(shape.Width, shape.Height, shape.Factor, shape.Portrait, 1, {})
				for i, name in TouchPlan.Order do
					local a = spots[name]
					T.truthy(a.Size * shape.Factor >= FINGER - 0.01, `{name} is {a.Size * shape.Factor} px`)
					T.truthy(a.X - a.Size / 2 >= 0 and a.X + a.Size / 2 <= shape.Width, `{name} across`)
					T.truthy(a.Y - a.Size / 2 >= 0 and a.Y + a.Size / 2 <= shape.Height, `{name} down`)
					for j = i + 1, #TouchPlan.Order do
						local b = spots[TouchPlan.Order[j]]
						local apart = math.max(math.abs(a.X - b.X), math.abs(a.Y - b.Y)) - (a.Size + b.Size) / 2
						T.truthy(apart >= 0, `{name} and {TouchPlan.Order[j]} overlap by {-apart}`)
					end
				end
			end)
		end
		T.it("a moved button is where it was put, and never outside", function()
			local spots = TouchPlan.spots(800, 400, 1, false, 1, { M1 = { 500, 250 }, Jump = { 1000, 1000 } })
			T.eq(spots.M1.X, 400)
			T.eq(spots.M1.Y, 100)
			T.eq(spots.Jump.X, 800 - spots.Jump.Size / 2)
			T.eq(spots.Jump.Y, 400 - spots.Jump.Size / 2)
		end)
	end)

	T.describe("FrameSums", function()
		local move = { Startup = 8, Active = 3, Recovery = 12 }
		T.it("a move is its three parts, one after the other", function()
			local parts = FrameSums.parts(move)
			T.eq(#parts, 3)
			T.eq(parts[2].From, 8)
			T.eq(parts[3].From, 11)
			T.eq(#FrameSums.parts({ Startup = 5, Active = 0, Recovery = 4 }), 2)
		end)
		T.it("who is free first", function()
			T.eq(FrameSums.gain(23, 9, 20), 6)
			T.eq(FrameSums.gain(23, 9, 10), -4)
			T.eq(FrameSums.gain(23, 40, 10), 10, "a shot that lands after the move is over")
		end)
	end)
end
