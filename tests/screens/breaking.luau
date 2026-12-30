--[[
	Pictures of things breaking, for the eye (docs/v3/MAP.md, section 5):
	  tools/viewer/viewer run tests/screens/breaking.luau [material ...] --out <folder>
	A strip for each material, as somebody sees it who stands in front of it: whole, cracked, going, lying, healing, whole.
]]

local roblox = require("@lune/roblox")

local Cast = require("../../tools/viewer/lib/Cast")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

-- at: the blow. from: where the player stands. lift, turn: how far the camera is beside them.
local PLACES: { [string]: any } = {
	wood = { At = Vector3.new(-134, 4.5, -146.4), From = Vector3.new(-129, 0, -157) },
	paper = { At = Vector3.new(129, 4.5, -112), From = Vector3.new(118.5, 0, -107) },
	stone = { At = Vector3.new(-138, 4.5, 103.6), From = Vector3.new(-133, 0, 92) },
	column = { At = Vector3.new(-125, 5, -89), From = Vector3.new(-119, 0, -76), Look = 6 },
	fence = { At = Vector3.new(116, 2, 77.5), From = Vector3.new(121, 0, 66) },
}
local TIMES = { 0.05, 0.25, 0.6, 1.8 }

return function(Stage: any, args: any)
	local out = args.options.out or "out/breaking"
	local wanted = if #args.words > 1 then { table.unpack(args.words, 2) } else {}
	local stage = Stage.new({
		players = { "Ann" },
		ping = 0.05,
		clientFps = 60,
		set = { "Place.Walls.ReturnSeconds=4", "Place.Walls.QuietSeconds=4" },
	})
	stage:advance(0.5)
	local ann, cast = stage:player("Ann"), Cast.find(stage)
	local place = stage:module("server", "World.Place")
	for name, spot in PLACES do
		if #wanted > 0 and not table.find(wanted, name) then
			continue
		end
		local from: any, at = spot.From, spot.At
		cast:become(ann, "Gotham", CFrame.lookAt(from, Vector3.new(at.X, from.Y, at.Z)))
		stage:advance(0.8)
		local look = at + Vector3.new(0, (spot.Look or 1.5), 0)
		local away = (from - at) * Vector3.new(1, 0, 1)
		local camera = { cf = CFrame.lookAt(from + away * 0.35 + Vector3.new(0, 6.5, 0), look), fov = 70 }
		local options = { camera = camera, gui = false, width = 800, height = 450 }
		local cells = {}
		local function take(times: { number })
			local some = ann:strip(times, options)
			stage:advance(times[#times] + 0.05)
			for _, cell in some do
				table.insert(cells, cell)
			end
		end
		local function blow(power: number)
			cast:onServer(function()
				place.breakAt(at, 3, power, nil)
			end)
		end
		take({ 0 })
		blow(1)
		take({ 0.5 })
		blow(2)
		take(TIMES)
		take({ 2.6, 3.4 })
		stage:sheet(`{out}/{name}.png`, cells, { columns = 4 })
		stage:draw() -- one at a time: a picture of the whole town takes room
	end
	stage:report()
end
