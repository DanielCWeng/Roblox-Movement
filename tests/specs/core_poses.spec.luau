local KeyframeSampler = require("../../src/shared/Core/KeyframeSampler")
local PoseLayers = require("../../src/shared/Core/PoseLayers")

local function anim(ease, looped)
	return {
		Name = "Test",
		Length = 1,
		Looped = looped or false,
		Keyframes = {
			{ T = 0, Pose = { Waist = { 0 } } },
			{ T = 0.5, Pose = { Waist = { 10 } }, Ease = ease },
			{ T = 1, Pose = { Waist = { 0 } }, Ease = ease },
		},
	}
end

local function waist(a, t)
	return KeyframeSampler.sample(a, t).Waist[1]
end

return function(T)
	T.describe("KeyframeSampler eases", function()
		T.it("Over goes past the pose and arrives on it", function()
			T.truthy(waist(anim("Over"), 0.4) > 10)
			T.near(waist(anim("Over"), 0.5), 10)
		end)
		T.it("Spline passes through its poses", function()
			T.near(waist(anim("Spline", true), 0.5), 10)
			T.near(waist(anim("Spline", true), 0), 0)
		end)
	end)

	T.describe("PoseLayers", function()
		T.it("covers arms and legs by their own shares", function()
			local pose = PoseLayers.cover({ LeftHip = { 20 } }, { LeftHip = { 40 }, Neck = { 30 } }, 1, 0)
			T.near(pose.LeftHip[1], 20)
			T.near(pose.Neck[1], 30)
		end)
		T.it("the waist takes over what the hips may not turn", function()
			local pose = PoseLayers.cover({}, { Root = { 0, 30 }, Waist = { 0, 10 } }, 1, 0)
			T.near(pose.Root[2], 0)
			T.near(pose.Waist[2], 40)
		end)
		T.it("angles go the short way round", function()
			local pose = PoseLayers.cover({ Root = { 0, 350 } }, { Root = { 0, 10 } }, 0.5, 0.5)
			T.near(pose.Root[2] % 360, 0)
		end)
		T.it("walking backwards keeps the hips in front and runs the steps back", function()
			local degrees, backwards = PoseLayers.stride(-10, 0)
			T.near(degrees, 0)
			T.eq(backwards, true)
			degrees, backwards = PoseLayers.stride(0, 10)
			T.near(degrees, -65)
			T.eq(backwards, false)
		end)
		T.it("time is bent so that the contact falls on the move's frame", function()
			T.near(PoseLayers.bendTime(0.2, 0.2, 0.6, 0.5, 1), 0.5)
			T.near(PoseLayers.bendTime(0.1, 0.2, 0.6, 0.5, 1), 0.25)
			T.near(PoseLayers.bendTime(0.6, 0.2, 0.6, 0.5, 1), 1)
		end)
	end)
end
