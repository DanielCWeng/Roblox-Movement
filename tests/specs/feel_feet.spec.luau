local Feel = require("../../src/shared/Config/Feel")
local Gait = require("../../src/shared/Core/Gait")
local MoveAllowance = require("../../src/shared/Core/MoveAllowance")

local FRAME = 1 / 60
local Walk = Feel.Walk

local function wish(changes: any?): any
	local w: any = {
		X = 0,
		Z = -1,
		Grounded = true,
		Share = 1,
		SprintAllowed = true,
		Walk = Walk.Speed,
		Sprint = Walk.SprintSpeed,
	}
	for key, value in changes or {} do
		w[key] = value
	end
	return w
end

-- Speed after so many seconds of the same wish.
local function after(state: any, seconds: number, w: any): number
	local x, z = 0, 0
	for _ = 1, math.floor(seconds / FRAME + 0.5) do
		x, z = Gait.step(state, w, FRAME)
	end
	return math.sqrt(x * x + z * z)
end

return function(T)
	T.describe("the feet", function()
		T.it("walk within 0.14 s, sprint 0.5 s after the start, and not without waiting", function()
			local state = Gait.new()
			T.near(after(state, 0.14, wish()), Walk.Speed, 0.01)
			T.near(after(state, 0.09, wish()), Walk.Speed, 0.01)
			T.near(after(state, 0.3, wish()), Walk.SprintSpeed, 0.01)
		end)
		T.it("stop from walking in 0.1 s and slide a little from a sprint", function()
			local still = wish({ Z = 0 })
			local state = Gait.new()
			after(state, 0.2, wish())
			T.eq(after(state, 0.1, still), 0)
			after(state, 1, wish())
			T.truthy(after(state, 0.05, still) > 10, "stopped dead")
			T.eq(after(state, 0.07, still), 0)
		end)
		T.it("give no sprint sideways with the lock on, and are slower backwards", function()
			local locked = { ForwardX = 1, ForwardZ = 0 }
			T.near(after(Gait.new(), 1, wish(locked)), Walk.Speed, 0.01)
			T.near(after(Gait.new(), 1, wish({ ForwardX = 0, ForwardZ = 1 })), Walk.BackwardsSpeed, 0.01)
		end)
		T.it("ease into a slowdown and out of it, and sprint again only later", function()
			local state = Gait.new()
			after(state, 1, wish())
			local first = after(state, FRAME, wish({ Share = 0.55 }))
			T.truthy(first > Walk.Speed * 0.55 + 2, "a jump in speed")
			T.near(after(state, 0.3, wish({ Share = 0.55 })), Walk.Speed * 0.55, 0.1)
			T.near(after(state, 0.2, wish()), Walk.Speed, 0.1)
			T.near(after(state, 0.5, wish()), Walk.SprintSpeed, 0.1)
		end)
		T.it("keep the speed in the air, where the stick only nudges", function()
			local state = Gait.new()
			after(state, 1, wish())
			T.near(after(state, 0.4, wish({ Grounded = false, Z = 0 })), Walk.SprintSpeed, 0.01)
			after(state, 0.2, wish({ Grounded = false, Z = 1 }))
			T.near(state.Z, -(Walk.SprintSpeed - Walk.AirAcceleration * 0.2), 0.01)
		end)
		T.it("never speed up while the stick turns round", function()
			local state = Gait.new()
			after(state, 1, wish())
			local before = Walk.SprintSpeed
			for _ = 1, 6 do
				local x, z = Gait.step(state, wish({ Z = 1 }), FRAME)
				local now = math.sqrt(x * x + z * z)
				T.truthy(now <= before + 0.01 or z > 0, `{before} to {now}`)
				before = now
			end
		end)
		T.it("go on from the speed a dash leaves them", function()
			local state = Gait.new()
			Gait.take(state, 0, -27, true)
			T.near(after(state, FRAME, wish()), Walk.SprintSpeed, 0.01)
		end)
	end)

	T.describe("the movement check", function()
		local function walked(bucket: any, seconds: number, speed: number): string
			local worst = "Fine"
			for _ = 1, math.floor(seconds / FRAME + 0.5) do
				local verdict = MoveAllowance.step(bucket, FRAME, 27, speed * FRAME)
				worst = if verdict == "TooFar" or worst == "TooFar" then "TooFar" else verdict
			end
			return worst
		end
		T.it("lets a sprint go on for ever", function()
			T.eq(walked(MoveAllowance.new(Feel.MoveBudget), 60, 27), "Fine")
		end)
		T.it("doesn't mind a second of silence and everything at once", function()
			local bucket = MoveAllowance.new(Feel.MoveBudget)
			walked(bucket, 3, 27)
			walked(bucket, 1, 0)
			T.truthy(MoveAllowance.step(bucket, FRAME, 27, 27) ~= "TooFar")
			T.eq(walked(bucket, 5, 27), "Fine")
		end)
		T.it("counts dashes and pushes", function()
			local bucket = MoveAllowance.new(Feel.MoveBudget)
			for _ = 1, 10 do
				MoveAllowance.allow(bucket, 17)
				walked(bucket, 0.3, 17 / 0.3)
				T.eq(walked(bucket, 0.5, 27), "Fine")
			end
		end)
		T.it("catches a teleport at once and a speed hack within a few seconds", function()
			T.eq(MoveAllowance.step(MoveAllowance.new(Feel.MoveBudget), FRAME, 27, 90), "TooFar")
			T.eq(walked(MoveAllowance.new(Feel.MoveBudget), 3, 50), "TooFar")
		end)
		T.it("permissions can't be saved up by standing still", function()
			local bucket = MoveAllowance.new(Feel.MoveBudget)
			MoveAllowance.allow(bucket, 200)
			walked(bucket, 10, 0)
			T.eq(bucket.Extra, 0)
		end)
	end)
end
