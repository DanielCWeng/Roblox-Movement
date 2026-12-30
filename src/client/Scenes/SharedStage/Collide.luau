--!strict
-- Two awakened fighters strike in the same moment, nobody gives way, and both are thrown back.

local Air = require("../Air")
local Blows = require("../Blows")
local ClientTypes = require("../../ClientTypes")

type Stage = ClientTypes.Stage

local CONTACT, APART = 0.38, 0.64 -- seconds
local THROWN = 6.5 -- studs
local MIDDLE = Vector3.new(0, 4.1, -3.2)

-- Two fists in the same place. For a moment nobody gives way; then the floor does.
local function bothStrike(stage: Stage)
	local pictures = Blows.collide(stage.Cast[1], stage.Cast[2], MIDDLE)
	stage:Impact(CONTACT, pictures)
	stage:Strike(1, "M1_4", CONTACT)
	stage:Strike(2, "M1_4", CONTACT)
	stage:Twos(0, CONTACT - 0.1)
	stage:Smear(1, "RightHand", CONTACT - 0.1, 0.16, (Blows.colors(stage.Cast[1])), 1.1)
	stage:Smear(2, "RightHand", CONTACT - 0.1, 0.16, (Blows.colors(stage.Cast[2])), 1.1)
	stage:Shake(CONTACT, Vector3.new(0.5, 0.3, 0), 0.25, 4)
	stage:Grade({ Saturation = -0.25, Contrast = 0.2 })
	-- Each is lit by the colour of the other one.
	stage:Rim(1, (Blows.colors(stage.Cast[2])), { Side = -1 })
	stage:Rim(2, (Blows.colors(stage.Cast[1])), { Side = 1 })
	Air.dust(stage, CONTACT, Vector3.new(0, 0.2, -3.2), 7)
	Air.shock(stage, CONTACT, MIDDLE, 9, Color3.fromRGB(246, 238, 220), 0.3, CFrame.Angles(math.pi / 2, 0, 0))
	stage:Sound("HitHeavy", CONTACT)
	stage:Sound("Rumble", APART)
	Air.motes(stage, MIDDLE, Vector3.new(5, 5, 7), {
		Glow = true,
		Color = Color3.fromRGB(255, 226, 160),
		Wind = Vector3.new(0, 7, 0),
		Count = 30,
		Size = 0.14,
	})
	for index = 1, 2 do
		stage:Strike(index, "M1_4", CONTACT, { Speed = 0.08, Fade = 0 })
		stage:Face(index, "Shout", CONTACT)
		stage:Pose(index, "SlidesBack", { At = APART, Fade = 0.05 })
	end
	-- They push: the picture trembles until it gives.
	for i = 1, 5 do
		stage:Shake(CONTACT + i * 0.05, Vector3.new(0.05, if i % 2 == 0 then 0.07 else -0.07, 0), 0.1, 0.5)
	end
	stage:Shake(APART, Vector3.new(0, 0.5, 0), 0.3, 2)
	Air.shatter(stage, APART, Vector3.new(0, 0, -3.2), 4.5, { Hang = 0.1 })
	Air.dust(stage, APART, Vector3.new(0, 0.2, 1), 6, { Way = Vector3.new(0, 0, 1) })
	Air.dust(stage, APART, Vector3.new(0, 0.2, -7.4), 6, { Way = Vector3.new(0, 0, -1) })
	stage:Each(function(t)
		local closer = 2.4 * math.clamp(1 - t / CONTACT, 0, 1)
		local away = THROWN * (1 - math.exp(-6 * math.max(0, t - APART)))
		stage:Place(1, CFrame.new(0, 0, -0.2 + closer + away))
		stage:Place(2, CFrame.new(0, 0, -6.2 - closer - away) * CFrame.Angles(0, math.pi, 0))
	end)
end

return { ["Both strike"] = bothStrike }
