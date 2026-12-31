--[[
	The built map against its budget and its palette (docs/v3/MAP.md, section 8; docs/v3/ART.md, section 2).
]]

local Arena = require("./Arena")
local Place = require("../../src/shared/Config/Place")

local BUDGET = Place.Budget
local SHADES = { "++", "+", "", "-", "--" }
-- Parts of chess pieces: shaded by client/Model/Pieces.
local PIECES = { Block = true, Cylinder = true, Ball = true, Wedge = true }
local NEAR = 0.012 -- of a colour channel: rounding

return function(T: any)
	local arena = Arena.new({ map = true, players = { "Watcher" } })
	arena:frames(30)
	local place = arena.server:service("Workspace").Place
	local parts, lights, shadowing, emitters = {}, 0, {}, 0
	for _, item in place:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item)
		elseif item:IsA("Light") then
			lights += 1
			if item.Shadows then
				table.insert(shadowing, item:GetFullName())
			end
		elseif item:IsA("ParticleEmitter") then
			emitters += 1
		end
	end

	T.it("stays within the budget of a phone", function()
		local by = {}
		for _, district in place:GetChildren() do
			local count = 0
			for _, item in district:GetDescendants() do
				count += if item:IsA("BasePart") then 1 else 0
			end
			table.insert(by, `{district.Name} {count}`)
		end
		table.sort(by)
		print(`  {#parts} parts, {lights} lights: {table.concat(by, ", ")}`)
		T.truthy(#parts <= BUDGET.Parts, `{#parts} parts`)
		T.truthy(lights <= BUDGET.Lights, `{lights} lights`)
		T.truthy(#shadowing <= BUDGET.ShadowLights, `lights with shadows: {table.concat(shadowing, ", ")}`)
		T.truthy(emitters <= BUDGET.Emitters, `{emitters} emitters`)
	end)

	T.it("what only this client sees stays small, too", function()
		local client = arena.stage:player("Watcher").client
		local count, by = 0, {}
		for _, item in client:service("Workspace"):GetDescendants() do
			if item:IsA("BasePart") and not (item:FindFirstAncestor("Place") or item:FindFirstAncestor("Fighters")) then
				count += 1
				local top = item
				while top.Parent and top.Parent.ClassName ~= "Workspace" do
					top = top.Parent
				end
				by[top.Name] = (by[top.Name] or 0) + 1
			end
		end
		local list = {}
		for name, number in by do
			table.insert(list, `{name} {number}`)
		end
		table.sort(list)
		print(`  {count} parts beside the map: {table.concat(list, ", ")}`)
		T.truthy(count <= 1000, `{count} parts`)
	end)

	T.it("every sign fills its board with its words", function()
		local small, count = {}, 0
		for _, item in place:GetDescendants() do
			if item:IsA("TextLabel") then
				count += 1
				if not item.TextScaled then
					table.insert(small, `"{item.Text}"`)
				end
			end
		end
		T.truthy(count > 0, "no signs found")
		T.truthy(
			#small == 0,
			`{#small} of {count} signs keep the default text size: {table.concat(small, ", ", 1, math.min(8, #small))}`
		)
	end)

	T.it("nothing moves and nothing falls", function()
		for _, part in parts do
			T.truthy(part.Anchored, part:GetFullName())
			local at = part.Position
			T.truthy(at.Y > Place.Subway.Line.Bed - 3, `{part:GetFullName()} at {at}`)
			T.truthy(
				math.max(math.abs(at.X), math.abs(at.Z)) < Place.Table.HalfSize + 60,
				`{part:GetFullName()} at {at}`
			)
		end
	end)

	T.it("uses the palette and nothing else", function()
		local paint = arena:get("MapKit.Paint")
		local config = arena:get("Config")
		local known = {}
		arena:run(function()
			local names = { "Plaster", "Lamp", "ColdLamp" }
			for name in config.Art.Colors do
				table.insert(names, name)
			end
			for _, name in names do
				for _, shade in SHADES do
					table.insert(known, paint.color(name .. shade))
				end
			end
		end)
		local vary = Place.Paints.Vary + NEAR
		for _, part in parts do
			if not string.match(part.Name, "^%a+[%+%-]*$") or PIECES[part.Name] then
				continue
			end
			local best = math.huge
			for _, color in known do
				best = math.min(
					best,
					math.max(
						math.abs(color.R - part.Color.R),
						math.abs(color.G - part.Color.G),
						math.abs(color.B - part.Color.B)
					)
				)
			end
			if best > vary then
				T.truthy(part.Transparency >= 1, `{part:GetFullName()} is {best} away from every paint`)
			end
		end
	end)
	T.eq(table.concat(arena:errors(), "\n"), "")
end
