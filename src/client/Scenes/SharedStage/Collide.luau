--!strict
-- Two awakened fighters strike in the same moment, nobody gives way, and both are thrown back.

local Air = require("../Air")
local Blows = require("../Blows")
local ClientTypes = require("../../ClientTypes")

type Stage = ClientTypes.Stage

local CONTACT = 0.38
local MIDDLE = Vector3.new(0, 4.1, -3.2)

local function rims(stage: Stage)
	-- Each is lit by the colour of the other one.
	stage:Rim(1, (Blows.colors(stage.Cast[2])), { Side = -1 })
	stage:Rim(2, (Blows.colors(stage.Cast[1])), { Side = 1 })
end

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
	rims(stage)
	Air.dust(stage, CONTACT, Vector3.new(0, 0.2, -3.2), 7)
	Air.shock(stage, CONTACT, MIDDLE, 9, Color3.fromRGB(246, 238, 220), 0.3, CFrame.Angles(math.pi / 2, 0, 0))
	stage:Sound("HitHeavy", CONTACT)
end

local function nobodyGivesWay(stage: Stage)
	for index = 1, 2 do
		stage:Strike(index, "M1_4", 0, { Speed = 0.08 })
		stage:Face(index, "Shout")
	end
	stage:Focus(7, 4, 0.7)
	stage:Grade({ Saturation = -0.25, Contrast = 0.25 })
	rims(stage)
	-- They push: the picture trembles all the time.
	for i = 0, 5 do
		stage:Shake(i * 0.08, Vector3.new(0.05, if i % 2 == 0 then 0.06 else -0.06, 0), 0.1, 0.5)
	end
	Air.motes(stage, MIDDLE, Vector3.new(5, 5, 7), {
		Glow = true,
		Color = Color3.fromRGB(255, 226, 160),
		Wind = Vector3.new(0, 7, 0),
		Count = 46,
		Size = 0.14,
	})
end

local function apart(stage: Stage)
	stage:Pose(1, "SlidesBack")
	stage:Pose(2, "SlidesBack")
	stage:Shake(0, Vector3.new(0, 0.5, 0), 0.3, 2)
	Air.shatter(stage, 0, Vector3.new(0, 0, -3.2), 4.5, { Hang = 0.1 })
	Air.dust(stage, 0, Vector3.new(0, 0.2, 1), 6, { Way = Vector3.new(0, 0, 1) })
	Air.dust(stage, 0, Vector3.new(0, 0.2, -7.4), 6, { Way = Vector3.new(0, 0, -1) })
	stage:Sound("Rumble")
end

return {
	["Both strike"] = bothStrike,
	["Nobody gives way"] = nobodyGivesWay,
	Apart = apart,
}
