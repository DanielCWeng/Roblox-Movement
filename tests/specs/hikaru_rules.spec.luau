-- Hikaru's own pure rules: the clocks of his domain, the side of his Premove, the fan of his arrows.
local ArrowFan = require("../../src/shared/Core/ArrowFan")
local BulletClock = require("../../src/shared/Core/BulletClock")
local Hikaru = require("../../src/shared/Characters/Hikaru")
local PremoveSide = require("../../src/shared/Core/PremoveSide")

local PARAMS = Hikaru.Domain.Params
local FRAME = 1 / 60

return function(T)
	-- Lets a clock run; returns the seconds until something happens and what it was.
	local function until_news(clock, busy: boolean, most: number)
		local passed = 0
		while passed < most do
			passed += FRAME
			local news = BulletClock.step(clock, FRAME, 1, busy, PARAMS)
			if news then
				return passed, news
			end
		end
		return passed, nil
	end

	T.describe("Hikaru: the clocks of One Plus Zero", function()
		T.it("a minute lasts ten seconds, then the flag falls, once", function()
			local clock = BulletClock.new(PARAMS, true)
			local seconds, news = until_news(clock, true, 20)
			T.eq(news, "Flag")
			T.near(seconds, 10, 0.05)
			T.eq(clock.Runs, false)
			T.eq(select(2, until_news(clock, false, 20)), nil)
		end)
		T.it("acting stops yours, gives time back and starts theirs", function()
			local mine, theirs = BulletClock.new(PARAMS, true), BulletClock.new(PARAMS, false)
			until_news(mine, true, 5)
			local left = mine.Left
			BulletClock.press(mine, { theirs }, PARAMS)
			T.near(mine.Left, left + PARAMS.ActionGives, 1e-6)
			T.eq(mine.Runs, false)
			T.eq(theirs.Runs, true)
			until_news(mine, false, 3)
			T.near(mine.Left, left + PARAMS.ActionGives, 1e-6, "it stands")
		end)
		T.it("never more than the minute, and a fallen flag stays down", function()
			local mine, theirs = BulletClock.new(PARAMS, true), BulletClock.new(PARAMS, true)
			BulletClock.press(mine, {}, PARAMS)
			T.eq(mine.Left, PARAMS.ClockStart)
			until_news(theirs, true, 20)
			BulletClock.press(mine, { theirs }, PARAMS)
			T.eq(theirs.Runs, false)
			BulletClock.press(theirs, { mine }, PARAMS)
			T.eq(theirs.Left, 0)
			T.eq(mine.Runs, false, "a fallen flag can't start anybody's clock")
		end)
		T.it("dawdling is noticed again and again, walking isn't dawdling", function()
			local clock = BulletClock.new(PARAMS, true)
			for _ = 1, 3 do
				local seconds, news = until_news(clock, false, 5)
				T.eq(news, "Idle")
				T.near(seconds, PARAMS.IdleSeconds, 0.05)
			end
			T.eq(select(2, until_news(clock, true, 3)), nil)
		end)
		T.it("whoever is immune has no clock to fear", function()
			local clock = BulletClock.new(PARAMS, true)
			for _ = 1, 60 * 20 do
				T.eq(BulletClock.step(clock, FRAME, 0, false, PARAMS), nil)
			end
			T.eq(clock.Left, PARAMS.ClockStart)
		end)
		T.it("is written like a clock", function()
			T.eq(BulletClock.text(60), "1:00")
			T.eq(BulletClock.text(6.2), "0:07")
			T.eq(BulletClock.text(0), "0:00")
		end)
	end)

	T.describe("Hikaru: the side of Premove", function()
		local function side(turned, right, back, before)
			return PremoveSide.choose({ Turned = turned, Right = right, Back = back }, before)
		end
		T.it("follows the camera, then the stick, and S is behind", function()
			T.eq(side(8, 0, 0), "Right")
			T.eq(side(-8, 1, 0), "Left", "the camera speaks louder")
			T.eq(side(0, -1, 0), "Left")
			T.eq(side(8, 0, 1), "Behind")
		end)
		T.it("stays where the ghost is when nobody says anything", function()
			T.eq(side(0, 0, 0), "Right")
			T.eq(side(1, 0, 0, "Behind"), "Behind")
		end)
		T.it("the three places are apart", function()
			local x, z = PremoveSide.offset("Left", 4)
			T.eq(x, -4)
			T.eq(z, 0)
			x, z = PremoveSide.offset("Behind", 4)
			T.eq(x, 0)
			T.eq(z, 4)
		end)
	end)

	T.describe("Hikaru: Fifteen Arrows", function()
		local params = Hikaru.Moves.ArrowStorm.Params
		T.it("fan from left to right over the whole angle", function()
			T.near(math.deg(ArrowFan.turn(1, params.Arrows, params.Degrees)), params.Degrees / 2, 1e-6)
			T.near(ArrowFan.turn(8, params.Arrows, params.Degrees), 0, 1e-6)
			T.near(math.deg(ArrowFan.turn(15, params.Arrows, params.Degrees)), -params.Degrees / 2, 1e-6)
			T.eq(ArrowFan.turn(1, 1, 70), 0)
		end)
		T.it("leave no hole for a body at the far end", function()
			local gap = params.Length * math.rad(params.Degrees) / (params.Arrows - 1)
			assert(gap < params.Width + 2, `{gap} studs between two arrows`)
		end)
		T.it("all go off while the move is active", function()
			assert(params.WarnFrames + params.Arrows * params.EveryFrames <= Hikaru.Moves.ArrowStorm.Active)
		end)
	end)
end
