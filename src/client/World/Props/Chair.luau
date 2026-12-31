--!strict
-- Chair: the swivel chair in the Cold Room. It turns away from whoever comes in.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bodies = require("../../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local ROOM = Config.Place.Districts.ColdHall.At
local AT = Vector3.new(ROOM[1] - 5.6, 0, ROOM[2] + Config.Place.ColdRoom.Table) -- server/World/Districts/ColdHall keeps the place free
local NOTICES = 30
local EASE = 2.2 -- per second

return {
	At = AT,
	Range = 90,
	Make = function(folder: Instance): (number, number) -> ()
		local bench = Bench.new(folder, CFrame.identity, 1):model("SwivelChair")
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			bench:rod(
				0.3,
				Vector3.new(0, 0.4, 0),
				Vector3.new(math.cos(a) * 1.5, 0.2, math.sin(a) * 1.5),
				"Ebony",
				DRAWN
			)
		end
		bench:disc(0.5, 1.5, CFrame.new(0, 1, 0), "Ebony+", DRAWN)
		bench:stand(2.6, 0.5, 2.5, 0, 1.7, 0, "Ebony", DRAWN)
		bench:stand(2.5, 3.6, 0.5, 0, 2.3, 1.2, "Ebony", DRAWN)
		bench:stand(1.9, 1, 0.6, 0, 5.4, 1.2, "Ebony+", DRAWN)
		for side = -1, 1, 2 do
			bench:stand(0.35, 0.3, 1.8, side * 1.4, 3, 0.2, "Ebony+", DRAWN)
			bench:stand(0.3, 1.2, 0.3, side * 1.4, 1.9, 0.6, "Ebony+", DRAWN)
		end
		local model = bench.Folder :: Model
		model.WorldPivot = CFrame.identity
		local angle = math.rad(-90)
		-- At its table from the start: nothing moves it while nobody is near.
		model:PivotTo(CFrame.new(AT) * CFrame.Angles(0, angle, 0))
		return function(_, dt)
			local own = Bodies.mine()
			local wanted = math.rad(-90) -- towards the table
			if own then
				local to = own.Root.Position - AT
				if Vector3.new(to.X, 0, to.Z).Magnitude < NOTICES then
					wanted = math.atan2(to.X, to.Z) -- its back is on +z: that side goes to the visitor
				end
			end
			local turn = (wanted - angle + math.pi) % (2 * math.pi) - math.pi
			angle += turn * (1 - math.exp(-EASE * dt))
			model:PivotTo(CFrame.new(AT) * CFrame.Angles(0, angle, 0))
		end
	end,
}
