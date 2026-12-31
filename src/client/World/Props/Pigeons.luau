--!strict
-- Pigeons: two birds folded out of paper on the largest stone table. They leave when somebody comes, and return.
-- When a table is slammed somewhere they are a metre up in the air first, and then they stare.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bodies = require("../../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local MapVoice = require("../MapVoice")

type Wing = { Part: BasePart, Side: number }
type Bird = { Model: Model, Wings: { Wing }, Home: CFrame, Gone: number, Phase: number }

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local park = Config.Place.Districts.Park.At
local TABLE = Vector3.new(park[1] - 43, 3.8, park[2] + 13) -- its top: server/World/Districts/Park
local SCARE = 11 -- studs
local AWAY = 9 -- seconds until they dare to come back
local FLIGHT = 1.6 -- seconds up or down
local START = { Seconds = 0.55, High = 2.6, Stares = 3.5 } -- the fright: in the air, studs, then without a movement

local function fold(folder: Instance, home: CFrame, phase: number): Bird
	local bench = Bench.new(folder, CFrame.identity, 1):model("Pigeon")
	bench:wedge(Vector3.new(0.5, 0.6, 1.5), CFrame.new(0, 0.6, 0) * CFrame.Angles(0, math.pi, 0), "Ivory", DRAWN)
	bench:wedge(Vector3.new(0.34, 0.5, 0.5), CFrame.new(0, 1.05, -0.65) * CFrame.Angles(0, math.pi, 0), "Ivory+", DRAWN)
	bench:block(Vector3.new(0.1, 0.1, 0.3), CFrame.new(0, 0.98, -1), "Flag", DRAWN)
	bench:block(Vector3.new(0.7, 0.05, 0.6), CFrame.new(0, 0.5, 0.95), "Ink++", DRAWN)
	local wings: { Wing } = {}
	for side = -1, 1, 2 do
		local wing: Wing = {
			Part = bench:block(
				Vector3.new(1.2, 0.06, 0.9),
				CFrame.identity,
				if side < 0 then "Ivory+" else "Ivory-",
				DRAWN
			),
			Side = side,
		}
		table.insert(wings, wing)
	end
	return { Model = bench.Folder :: Model, Wings = wings, Home = home, Gone = -math.huge, Phase = phase }
end

local function scared(): boolean
	for _, body in Bodies.all() do
		if (body.Root.Position - TABLE).Magnitude < SCARE then
			return true
		end
	end
	return false
end

-- since: seconds from the slam.
local function place(bird: Bird, now: number, since: number)
	local startled = since < START.Seconds + START.Stares
	local hop = math.clamp(since / START.Seconds, 0, 1)
	local left = now - bird.Gone
	local out = if left < FLIGHT
		then left / FLIGHT
		elseif left < AWAY then 1
		else 1 - math.clamp((left - AWAY) / FLIGHT, 0, 1)
	local flying = out > 0 and out < 1
	local rise = out * out * 26
	local around = CFrame.Angles(0, bird.Phase + out * 2.4, 0) * CFrame.new(0, 0, -out * 22)
	-- On the table they peck.
	local peck = if flying or startled then 0 else math.max(0, math.sin(now * 2.2 + bird.Phase * 5)) ^ 8 * 0.6
	local at = CFrame.new(bird.Home.Position)
		* around
		* CFrame.new(0, rise + START.High * 4 * hop * (1 - hop), 0)
		* CFrame.Angles(if flying then 0.3 else -peck, bird.Home.LookVector.X * 2, 0)
	bird.Model:PivotTo(if out >= 1 then CFrame.new(0, 5000, 0) else at)
	local flap = if flying or (hop > 0 and hop < 1) then math.sin(now * 26 + bird.Phase) * 1.1 else -1.25
	for _, wing in bird.Wings do
		wing.Part.CFrame = at
			* CFrame.new(wing.Side * 0.22, 0.85, 0.1)
			* CFrame.Angles(0, 0, wing.Side * flap)
			* CFrame.new(wing.Side * 0.6, 0, 0)
	end
end

return {
	At = TABLE,
	Range = 130,
	Make = function(folder: Instance): (number, number) -> ()
		local birds = {
			fold(folder, CFrame.lookAlong(TABLE + Vector3.new(-3.6, 0, 3.4), Vector3.new(0.4, 0, -1)), 0.4),
			fold(folder, CFrame.lookAlong(TABLE + Vector3.new(4.4, 0, 1.6), Vector3.new(-1, 0, -0.3)), 2.1),
		}
		local slammed = -math.huge
		Events.TableShook:Connect(function(at, reach)
			local hear = (at - TABLE).Magnitude < (reach or Config.Place.Shaken.Reach)
			if hear and os.clock() - slammed > START.Seconds + START.Stares then
				slammed = os.clock()
				MapVoice.once("Wings", TABLE)
			end
		end)
		return function(now)
			local afraid = scared()
			for i, bird in birds do
				local since = now - bird.Gone
				if afraid and since > AWAY + FLIGHT then
					bird.Gone = now + (i - 1) * 0.15
					MapVoice.once("Wings", TABLE)
				elseif afraid and since > FLIGHT and since < AWAY then
					bird.Gone = now - FLIGHT -- they wait until it is quiet
				end
				place(bird, now, os.clock() - slammed)
			end
		end
	end,
}
