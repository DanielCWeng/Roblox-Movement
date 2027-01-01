--[[
	Edges don't stop a runner (docs/v3/FEEL.md, section 2): whoever runs into one with a shoulder is moved past it
	(Control/Slip), and whoever presses a direction in vain because things are all around them is let out (Control/Release):
	never through a wall, never against a flat one, and not while somebody else has a say in where they are.
]]

local roblox = require("@lune/roblox")

local Runner = require("./Runner")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local NORTH = -Vector3.zAxis

return function(T: any)
	local runner = Runner.new({ ping = 0.08, box = true, set = { "Place.Empty=true" } })
	local release = runner.stage:module(runner.player, "Control.Release")
	local own = runner.stage:module(runner.player, "Control.Own")
	local rules = runner.stage:module(runner.player, "Shared.Config").Feel

	local function stand(size: any, x: number, z: number, y: number?)
		runner:block(size, CFrame.new(x, (y or 0) + size.Y / 2, z))
	end

	local function run(script: string, seconds: number): any
		runner:start(Vector3.zero, NORTH)
		runner:script(script)
		for _ = 1, seconds * runner.fps do
			runner:frame()
		end
		return runner:feet()
	end

	T.it("one shoulder at an edge: on past it", function()
		local cases = {
			{ "a post, straight ahead", 1.4, 0 },
			{ "a post, a little to the side", 1.4, 0.5 },
			{ "the corner of a wall", 20, 10.4 },
			{ "the corner of a wall, by a hair", 20, 10.9 },
			{ "the other corner", 20, -10.6 },
		}
		local stopped = 0 -- by a hair one may also get past without help
		for _, case in cases do
			runner:clear()
			stand(Vector3.new(case[2], 14, 4), case[3], -12)
			T.truthy(run("0 W:1.6", 1.6).Z < -18, `{case[1]}: {runner:feet()}`)
			local speed = rules.Slip.StoppedSpeed
			rules.Slip.StoppedSpeed = -math.huge
			stopped += if run("0 W:1.6", 1.6).Z > -12 then 1 else 0
			rules.Slip.StoppedSpeed = speed
		end
		T.truthy(stopped >= 3, `without the rule only {stopped} of {#cases} stop: this tests nothing`)
	end)

	T.it("through a doorway beside its middle", function()
		for _, x in { -3.6, 3.4, 4.6 } do -- a door 6 wide
			runner:clear()
			stand(Vector3.new(20, 14, 2), 13 - x, -12)
			stand(Vector3.new(20, 14, 2), -13 - x, -12)
			T.truthy(run("0 W:1.6", 1.6).Z < -16, `{x} from the middle: {runner:feet()}`)
		end
	end)

	T.it("a flat wall is a wall: nobody slides along it or is pushed off it", function()
		runner:clear()
		stand(Vector3.new(40, 14, 2), 0, -12)
		local before = release.Count
		local feet = run("0 W:4", 4)
		T.near(feet.X, 0, 0.3)
		T.truthy(feet.Z > -11 and feet.Z < -9.5, tostring(feet))
		T.eq(release.Count, before)
	end)

	-- Four blocks around the place where one stands, this much room between them.
	local function pit(room: number, high: number)
		runner:clear()
		for side = -1, 1, 2 do
			stand(Vector3.new(6, high, 12), side * (room / 2 + 3), 0)
			stand(Vector3.new(room, high, 3), 0, side * (room / 2 + 1.5))
		end
	end

	-- Seconds until the feet are two studs from the middle; nil if they stay.
	local function out(seconds: number): number?
		runner:start(Vector3.zero, NORTH)
		runner:script(`0 W:{seconds}`)
		for frame = 1, seconds * runner.fps do
			runner:frame()
			local feet = runner:feet()
			if math.max(math.abs(feet.X), math.abs(feet.Z)) > 2 then
				return frame / runner.fps
			end
		end
		return nil
	end

	T.it("shut in on all sides and pressing on: out after a second and a half", function()
		pit(2.3, 4)
		local after = out(4)
		T.truthy(after and after > rules.Release.PushedSeconds and after < 3, tostring(after))
	end)

	T.it("but not where the walls are higher than one can be lifted", function()
		pit(2.3, 14)
		T.eq(out(6), nil, tostring(runner:feet()))
	end)

	T.it("and not while one is stunned, held or in a scene", function()
		pit(2.3, 4)
		local can = own.canAct
		own.canAct = function()
			return false, "Stunned"
		end
		T.eq(out(4), nil)
		own.canAct = can
	end)

	T.eq(runner.client.errors, 0, "script errors")
end
