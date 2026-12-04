local Config = require("../../src/shared/Config")
local Sampler = require("../../src/shared/Core/KeyframeSampler")
local Poses = require("../../src/shared/Animations/Poses")
local Library = require("../../src/shared/Animations/Library")
local MoveDefs = require("../../src/shared/Characters/MoveDefs")
local Gotham = require("../../src/shared/Characters/Gotham")
local TrainingDummy = require("../../src/shared/Characters/TrainingDummy")

return function(T)
	local fps = Config.FPS
	local anims = Library.build(Config, Sampler, Poses)

	T.describe("KeyframeSampler", function()
		local a = { Name = "t", Length = 1, Looped = false, Keyframes = {
			{ T = 0, Pose = { Waist = { 0, 0, 0 } } },
			{ T = 1, Pose = { Waist = { 90, 0, 0 } } },
		} }
		T.it("interpolates linearly by default", function()
			T.near(Sampler.sample(a, 0.5).Waist[1], 45)
		end)
		T.it("clamps after the end of a one-shot", function()
			T.near(Sampler.sample(a, 5).Waist[1], 90)
		end)
		T.it("mirrors left/right and negates yaw/roll", function()
			local m = Sampler.mirrorPose({ LeftShoulder = { 10, 20, 30, 1, 2, 3 } })
			T.truthy(m.RightShoulder ~= nil)
			T.eq(m.RightShoulder[1], 10)
			T.eq(m.RightShoulder[2], -20)
			T.eq(m.RightShoulder[3], -30)
			T.eq(m.RightShoulder[4], -1)
		end)
		T.it("easing curves start at 0 and end at 1", function()
			for _, style in { "Linear", "In", "Out", "InOut" } do
				T.near(Sampler.ease(style, 0), 0)
				T.near(Sampler.ease(style, 1), 1)
			end
		end)
	end)

	T.describe("Animation library", function()
		T.it("every animation's keyframes are in order and inside its length", function()
			for name, anim in anims do
				local last = -1
				for _, k in anim.Keyframes do
					T.truthy(k.T >= last, name .. " keyframes out of order")
					T.truthy(k.T <= anim.Length + 1e-9, name .. " keyframe past the end")
					last = k.T
				end
			end
		end)
		T.it("every override slot has a generated animation and vice versa", function()
			for name in Config.AnimationOverrides do
				T.truthy(anims[name] ~= nil, "no generated animation for override slot " .. name)
			end
			for name in anims do
				T.truthy(Config.AnimationOverrides[name] ~= nil, "no override slot for " .. name)
			end
		end)
		T.it("every move's animation exists", function()
			for _, def in { Gotham.build(Config, MoveDefs), TrainingDummy.build(Config, MoveDefs) } do
				for id, m in def.Moves do
					local name = m.Animation
					if name == "DashSide" or name == "EnPassant" then
						name ..= "Left"
					end
					T.truthy(anims[name] ~= nil, id .. " uses missing animation " .. tostring(m.Animation))
				end
			end
		end)
		T.it("M1 animations last exactly the move's frames and strike on the first active frame", function()
			for i, h in Config.M1.Hits do
				local anim = anims["M1_" .. i]
				T.near(anim.Length, (h.Startup + h.Active + h.Recovery) / fps)
				T.near(anim.Keyframes[3].T, h.Startup / fps, 1e-9, "strike pose time for M1_" .. i)
				T.near(anim.Keyframes[4].T, (h.Startup + h.Active) / fps)
			end
		end)
		T.it("dash animations match dash frame data", function()
			T.near(anims.DashSideLeft.Length, Config.Dash.Side.TotalFrames / fps)
			T.near(anims.DashSideRight.Length, Config.Dash.Side.TotalFrames / fps)
			T.near(anims.DashBack.Length, Config.Dash.Back.TotalFrames / fps)
		end)
		T.it("Rook release pose lands on frame 19 (after the 18f startup)", function()
			T.near(anims.RookThrow.Keyframes[3].T, Config.Characters.Gotham.Rook.StartupFrames / fps)
		end)
	end)
end
