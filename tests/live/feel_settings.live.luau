--[[
	What a player can change about the controls and the picture does what it says (src/shared/Config/Settings.luau).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60

return function(T: any)
	-- A fight in which A has chosen something else than the default.
	local function with(chosen: { [string]: any }, options: any): any
		local duel = Duel.new(options)
		local settings = duel.stage:module(duel.a.player, "Modes.Settings")
		duel.a.player.client.scheduler:spawn(function()
			for id, value in chosen do
				settings.set(id, value)
			end
		end)
		duel:run(FRAME)
		return duel
	end

	local function pace(duel: any, t: number): number
		return duel.a:covered("own", t - 3 * FRAME, t) / (3 * FRAME)
	end

	T.describe("sprint by itself, off", function()
		T.it("one press of W walks, two sprint, and letting go ends it", function()
			local duel = with({ AutoSprint = false }, { ping = 0.08, distance = 200, lock = true })
			duel.a:script("0.1 W:1.2, 1.8 W:0.08, 1.95 W:1.2, 3.8 W:1")
			duel:run(5)
			T.near(pace(duel, 1.2), Feel.Walk.Speed, 1, "one press")
			T.near(pace(duel, 3), Feel.Walk.SprintSpeed, 1, "two presses")
			T.near(pace(duel, 4.7), Feel.Walk.Speed, 1, "one press later")
			T.eq(duel:problems(), "")
		end)
	end)

	T.describe("hold to keep punching", function()
		for _, on in { true, false } do
			T.it(`is {if on then "on" else "off"}`, function()
				local duel = with({ HoldM1 = on }, { ping = 0.08, distance = 90 })
				duel.a:script("0.1 M1:2")
				duel:run(2)
				local seen, count = {}, 0
				for _, one in duel.a.own do
					if one.cast and not seen[one.cast] then
						seen[one.cast] = true
						count += 1
					end
				end
				T.eq(count, if on then 4 else 1)
			end)
		end
	end)

	T.it("climbing over things by itself, off: a low block stops them", function()
		local duel = with({ AutoVault = false }, { ping = 0.08, distance = 200, lock = true })
		for _, machine in { duel.stage.server, duel.a.player.client } do
			local block = machine.globals.Instance.new("Part")
			block.Anchored = true
			block.Size = roblox.Vector3.new(20, 4, 4)
			block.CFrame = roblox.CFrame.new(0, 2, -30)
			block.Parent = machine:service("Workspace")
		end
		duel.a:script("0.1 W:2.4")
		duel:run(2.4)
		T.truthy(duel.a.own[#duel.a.own].at.Z > -28.5, "went over it")
	end)

	T.it("keep the lock when I am hit, off: a hit lets go of it, a block doesn't", function()
		for _, blocks in { false, true } do
			local duel = with({ LockOnStun = false }, { ping = 0.08, distance = 5, lock = true })
			duel.a:script(if blocks then "0.1 F:1" else "")
			duel.b:script("0.4 M1")
			duel:run(1)
			local lock = duel.stage:module(duel.a.player, "Control.ShiftLock")
			T.eq(lock.isOn(), blocks, `block {blocks}`)
		end
	end)

	T.it("the lock key can be the other one", function()
		local duel = with({ LockKey = "Left Ctrl" }, { distance = 90 })
		local lock = duel.stage:module(duel.a.player, "Control.ShiftLock")
		duel.a:script("0.1 LeftShift")
		duel:run(0.3)
		T.falsy(lock.isOn(), "Shift still does it")
		duel.a:script("0 LeftControl")
		duel:run(0.2)
		T.truthy(lock.isOn(), "Ctrl doesn't")
		T.eq(duel.stage:module(duel.a.player, "Control.Input").label("Lock"), "Ctrl")
	end)

	T.it("field of view is the player's own, and a sprint adds to it", function()
		local duel = with({ FieldOfView = 90 }, { distance = 200, lock = true })
		local camera = duel.a.player.client:service("Workspace").CurrentCamera
		duel:run(0.5)
		T.near(camera.FieldOfView, 90, 0.1)
		duel.a:script("0 W:1.5")
		duel:run(1.4)
		T.near(camera.FieldOfView, 90 + Feel.Camera.SprintFov, 0.5)
	end)

	T.it("aim help pulls a skill on touch onto somebody it would nearly hit, unless it is off", function()
		for choice, pulled in { Off = false, Normal = true } do
			local duel = with({ AimHelp = choice }, { distance = 20, lock = true })
			duel.a:script("0 look:10")
			duel:run(0.3)
			local aim = duel.stage:module(duel.a.player, "Control.Aim")
			aim.Device = "Touch"
			local direction, body
			duel.a.player.client.scheduler:spawn(function()
				direction, body = aim.skill(40)
			end)
			duel:run(FRAME)
			T.eq(body ~= nil, pulled, choice)
			T.near(math.deg(math.atan2(-direction.X, -direction.Z)), if pulled then 0 else 10, 1, choice)
		end
	end)

	T.it("no shake at 0", function()
		for _, size in { 1, 0 } do
			local duel = with({ Shake = size }, { distance = 5, lock = true })
			duel.b:script("0.1 M1:2")
			local camera = duel.a.player.client:service("Workspace").CurrentCamera
			local most = 0
			for _ = 1, 100 do
				duel:run(FRAME)
				local _, _, roll = camera.CFrame:ToEulerAnglesYXZ()
				most = math.max(most, math.abs(math.deg(roll)))
			end
			T.eq(most > 0.02, size > 0, `{most} degrees of roll at {size}`)
		end
	end)
end
