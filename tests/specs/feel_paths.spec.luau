local Feel = require("../../src/shared/Config/Feel")
local FlightView = require("../../src/shared/Core/FlightView")
local Paths = require("../../src/shared/Core/Paths")
local RoomAhead = require("../../src/shared/Core/RoomAhead")

local FRAME = 1 / 60
local GRAVITY = 196.2

local function sideDash(): any
	return Paths.dash("Side", Feel.Dash.Side, 0, 0)
end

-- Draws a path while the real body comes `late` frames behind, in packets of three frames. Returns the drawn places.
local function watch(path: any, late: number, stays: boolean?): { { Along: number, Up: number } }
	local view = FlightView.new(path)
	local drawn = {}
	local function real(frame: number): (number, number)
		local f = math.max(0, frame - late)
		if stays then
			return 0, 0
		elseif path.Mode ~= "Fall" and f > path.Frames then
			f = path.Frames
		end
		local along, _, up = path.At(f)
		if path.Mode == "Fall" and f > 3 and up < 0 then
			-- It landed: the last place above the floor.
			while up < 0 do
				f -= 0.05
				along, _, up = path.At(f)
			end
			up = 0
		end
		return along, up
	end
	local over = false
	for frame = 1, 120 do
		local along, up = real(frame - 1)
		if over then
			break
		end
		local ahead, above, arrived = FlightView.step(view, FRAME, 1, math.huge, 0, along, up)
		local nowAlong, nowUp = real(frame) -- Roblox moves it after us
		table.insert(drawn, { Along = nowAlong + ahead, Up = nowUp + above })
		over = arrived
	end
	return drawn
end

return function(T)
	T.describe("a leap with a side", function()
		local leap = { Kind = "Leap", At = 3, Frames = 11, Distance = 12, Height = 1.5, Side = 5, Beside = true }
		T.it("goes as far as the target is, and never farther than it can", function()
			T.eq(Paths.leap(leap, -1, 8).Distance, 8)
			T.eq(Paths.leap(leap, -1, 8).Side, -5)
			T.eq(Paths.leap(leap, 1, 40).Distance, 12)
			T.eq(Paths.leap(leap, 1, 0).Distance, 4)
		end)
		T.it("goes all the way when nobody is there, and leaves the data alone", function()
			T.eq(Paths.leap(leap, 1, nil).Distance, 12)
			T.eq(leap.Side, 5)
		end)
	end)

	T.describe("paths", function()
		T.it("every dash covers its distance and only gets slower", function()
			for kind, dash in
				{ Side = Feel.Dash.Side, Back = Feel.Dash.Back, Front = Feel.Dash.Front, Chase = Feel.Dash.Chase } :: any
			do
				local path = Paths.dash(kind, dash, 0, 0)
				T.near((path.At(path.Frames)), dash.Distance, 1e-3, kind)
				local before = math.huge
				for f = 1, path.Frames do
					local step = (path.At(f)) - (path.At(f - 1))
					T.truthy(step <= before + 1e-9, `{kind} speeds up at frame {f}`)
					before = step
				end
				T.near(before * 60, dash.ExitSpeed, 6, kind)
			end
		end)
		T.it("a throw is as far and as high as the data say", function()
			for _, launch in
				{ { Distance = 14, Height = 4 }, { Distance = 4, Height = 12 }, { Distance = 25, Height = 7 } }
			do
				local path = Paths.throw(launch, GRAVITY)
				local top = 0
				for f = 0, path.Frames, 0.5 do
					local _, _, up = path.At(f)
					top = math.max(top, up)
				end
				local along, _, up = path.At(path.Frames)
				T.near(top, launch.Height, 0.05)
				T.near(along, launch.Distance, 0.05)
				T.near(up, 0, 0.05)
			end
		end)
		T.it("a dash goes past people, a step stops in front of them", function()
			T.eq(sideDash().StopShort, nil)
			local step = Paths.of({ Kind = "Step", At = 1, Distance = 2.2, Frames = 8 } :: any)
			T.truthy(step and step.StopShort)
		end)
	end)

	T.describe("room ahead", function()
		T.it("ends in front of somebody in the way, and nobody else counts", function()
			local others = { { X = 0, Z = -10 }, { X = 5, Z = -3 }, { X = 0, Z = 4 } }
			T.near(RoomAhead.studs(0, -1, others, 3), 7, 1e-6)
			T.eq(RoomAhead.studs(1, 0, {}, 3), math.huge)
		end)
		T.it("two bodies on one spot move apart, softly", function()
			local x = RoomAhead.pushOut({ { X = 0.5, Z = 0 } }, 2.2, 14)
			T.truthy(x < 0 and x > -14)
			T.truthy((RoomAhead.pushOut({ { X = 0, Z = 0 } }, 2.2, 14)) ~= 0)
			T.eq((RoomAhead.pushOut({ { X = 3, Z = 0 } }, 2.2, 14)), 0)
		end)
	end)

	T.describe("somebody else's flight", function()
		T.it("is drawn from the first frame, whatever comes late", function()
			for _, late in { 4, 10, 18 } do
				local drawn = watch(sideDash(), late)
				T.near(drawn[1].Along, (sideDash().At(1)), 0.05, `late by {late}`)
				T.near(drawn[18].Along, 17, 0.7, `late by {late}`)
			end
		end)
		T.it("shows in one frame only that the body has started to move, and is steady otherwise", function()
			local path = sideDash()
			for _, late in { 4, 10, 18 } do
				local drawn = watch(path, late)
				local jerks = 0
				for f = 2, 18 do
					local step = drawn[f].Along - drawn[f - 1].Along
					local ideal = (path.At(f)) - (path.At(f - 1))
					local off = math.abs(step - ideal)
					T.truthy(off < 1.7, `late by {late}, frame {f}: {step}, not {ideal}`)
					jerks += if off > 0.35 then 1 else 0
				end
				T.truthy(jerks <= 1, `late by {late}: {jerks} jerks`)
			end
		end)
		T.it("a throw is drawn onto the floor and stays there", function()
			local drawn = watch(Paths.throw({ Distance = 14, Height = 4 }, GRAVITY), 10)
			local last = drawn[#drawn]
			T.near(last.Along, 14, 0.4)
			T.near(last.Up, 0, 0.3)
			for f, place in drawn do
				T.truthy(place.Up > -0.35, `frame {f} is {place.Up} under the floor`)
			end
		end)
		T.it("gives up on a body that never comes", function()
			T.truthy(#watch(sideDash(), 0, true) < 80)
		end)
	end)
end
