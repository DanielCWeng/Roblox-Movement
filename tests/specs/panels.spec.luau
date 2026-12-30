local Panels = require("../../src/shared/Core/Panels")

local function volume(box)
	return box.SizeX * box.SizeY * box.SizeZ
end

local BLOCKS = {
	{ 16, 20, 2 }, -- a wall of the Playing Hall
	{ 2, 20, 22 },
	{ 26, 2, 24 }, -- a piece of its lid
	{ 24.4, 7.5, 31.4 }, -- a shoe box
	{ 0.5, 0.4, 38 }, -- a rail
	{ 1, 7, 1 }, -- a post
	{ 1, 1, 1 },
}

return function(T)
	T.describe("Panels", function()
		T.it("fill their block and never overlap", function()
			for seed, size in BLOCKS do
				local cut = Panels.cut(size[1], size[2], size[3], seed)
				local sum = 0
				for i, panel in cut.Panels do
					sum += volume(panel.Box)
					for k = i + 1, #cut.Panels do
						local a, b = panel.Box, cut.Panels[k].Box
						local apart = math.max(
							math.abs(a.X - b.X) - (a.SizeX + b.SizeX) / 2,
							math.abs(a.Y - b.Y) - (a.SizeY + b.SizeY) / 2,
							math.abs(a.Z - b.Z) - (a.SizeZ + b.SizeZ) / 2
						)
						T.truthy(apart > -0.001, `block {seed}: {i} and {k} overlap`)
					end
				end
				T.near(sum, size[1] * size[2] * size[3], 0.01)
				T.truthy(#cut.Panels <= 90, `block {seed} has {#cut.Panels} panels`)
			end
		end)
		T.it("leave exactly the rest, in few boxes", function()
			for seed, size in BLOCKS do
				local cut = Panels.cut(size[1], size[2], size[3], seed)
				local whole = Panels.left(cut, {})
				T.eq(#whole, 1, `block {seed} whole`)
				local gone, missing = {}, 0
				for i, panel in cut.Panels do
					if (i * 7 + seed) % 5 == 0 then
						gone[i] = true
						missing += volume(panel.Box)
					end
				end
				local sum = 0
				for _, box in Panels.left(cut, gone) do
					sum += volume(box)
				end
				T.near(sum + missing, size[1] * size[2] * size[3], 0.01)
			end
		end)
		T.it("one hole in a wall costs only a few boxes", function()
			local cut = Panels.cut(22, 20, 2, 3)
			local gone = {}
			for i, panel in cut.Panels do
				if math.abs(panel.Box.X) < 4 and panel.Box.Y < 0 then
					gone[i] = true
				end
			end
			T.truthy(#Panels.left(cut, gone) <= 7, `{#Panels.left(cut, gone)} boxes`)
		end)
		T.it("a round block is only cut across", function()
			local cut = Panels.cut(19, 2.6, 2.6, 1, true)
			T.eq(#cut.Panels, 5)
			for _, panel in cut.Panels do
				T.near(panel.Box.SizeY, 2.6, 0.001)
				T.near(panel.Box.SizeZ, 2.6, 0.001)
			end
			T.eq(#Panels.cut(1.1, 28, 28, 1, true).Panels, 1)
		end)
		T.it("what hangs in the air is loose, what touches an edge isn't", function()
			local cut = Panels.cut(20, 20, 2, 1)
			T.eq(#Panels.loose(cut, {}), 0)
			local gone, island = {}, nil
			for i, panel in cut.Panels do
				if not panel.Edge then
					if not island then
						island = i
					else
						gone[i] = true
					end
				end
			end
			for _, other in Panels.neighbours(cut, island) do
				gone[other] = true
			end
			T.eq(#Panels.loose(cut, gone), 1)
		end)
		T.it("survive being written and read", function()
			local set = { [1] = true, [17] = true, [90] = true }
			T.eq(#Panels.write(set), 3)
			local back = Panels.read(Panels.write(set))
			for i = 1, 90 do
				T.eq(back[i], set[i])
			end
		end)
		T.it("a strip loses what lies in front of the hole", function()
			local rest = Panels.rest(-10, 10, { { 2, 4 }, { -3, 2.5 } }, 0.5)
			T.eq(#rest, 2)
			T.near(rest[1][2], -3, 0.001)
			T.near(rest[2][1], 4, 0.001)
			T.eq(#Panels.rest(-10, 10, { { -11, 11 } }, 0.5), 0)
		end)
	end)
end
