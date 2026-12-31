--[[
	The camera: over the shoulder with the lock on, never inside a wall, first person with the own arms, and the weight that
	blows give it (docs/v3/FEEL.md, section 8).
]]

local roblox = require("@lune/roblox")

local Duel = require("./Duel")
local Feel = require("../../src/shared/Config/Feel")

local FRAME = 1 / 60
local Vector3 = roblox.Vector3

return function(T: any)
	local function camera(duel: any): any
		return duel.a.player.client:service("Workspace").CurrentCamera
	end

	-- Studs the view stands to the right of the body; A looks along -z.
	local function beside(duel: any): number
		return camera(duel).CFrame.Position.X - duel.a.own[#duel.a.own].at.X
	end

	local function wall(duel: any, x: number)
		for _, machine in { duel.stage.server, duel.a.player.client } do
			local block = machine.globals.Instance.new("Part")
			block.Name = "Wall"
			block.Anchored = true
			block.Size = Vector3.new(2, 20, 60)
			block.CFrame = roblox.CFrame.new(x + 1, 10, 0)
			block.Parent = machine:service("Workspace")
		end
	end

	T.describe("the shoulder", function()
		T.it("moves over within a fifth of a second, without a jump, and back", function()
			local duel = Duel.new({ distance = 40 })
			local most = Feel.Camera.ShoulderOffset[1] / 4 -- studs in one frame
			duel:run(0.1)
			T.near(beside(duel), 0, 0.05)
			for _, on in { true, false } do
				local start, last = beside(duel), beside(duel)
				duel.a:script(`0 lock:{if on then "on" else "off"}`)
				for _ = 1, 14 do
					duel:run(FRAME)
					T.truthy(math.abs(beside(duel) - last) < most, `{math.abs(beside(duel) - last)} studs in one frame`)
					last = beside(duel)
				end
				T.near(last, if on then Feel.Camera.ShoulderOffset[1] else 0, 0.2, `from {start}`)
			end
			T.eq(duel:problems(), "")
		end)
		T.it("stays on this side of a wall", function()
			for _, x in { 1.6, 1.2 } do
				local duel = Duel.new({ distance = 40 })
				wall(duel, x)
				duel.a:script("0 lock:on")
				duel:run(0.6)
				T.truthy(beside(duel) <= x - Feel.Camera.WallRadius + 0.05, `{beside(duel)} beside, the wall is at {x}`)
			end
		end)
	end)

	T.it("a wall behind the back brings the view in front of it at once, and it goes back gently", function()
		local duel = Duel.new({ distance = 40 })
		duel:run(0.1)
		local own = duel.a.own[#duel.a.own].at
		local function behind(): number
			return camera(duel).CFrame.Position.Z - own.Z
		end
		local far = behind()
		T.truthy(far > 8, `only {far} studs behind`)
		local blocks = {}
		for _, machine in { duel.stage.server, duel.a.player.client } do
			local block = machine.globals.Instance.new("Part")
			block.Anchored = true
			block.Size = Vector3.new(60, 40, 2)
			block.CFrame = roblox.CFrame.new(0, 10, own.Z + 6)
			block.Parent = machine:service("Workspace")
			table.insert(blocks, block)
		end
		duel:run(2 * FRAME)
		T.truthy(behind() < 5, `the view is {behind()} studs behind, the wall 5`)
		for _, block in blocks do
			block.Transparency = 0.5 -- one can see through it
		end
		duel:run(2 * FRAME)
		T.truthy(behind() < far - 2, "back out in one leap")
		duel:run(1)
		T.near(behind(), far, 0.3, "glass is no wall")
		for _, block in blocks do
			block.Transparency = 1
			block:SetAttribute("Hides", true)
		end
		duel:run(2 * FRAME)
		T.truthy(behind() < 5, "the unseen body of a statue hides as well as a wall")
		T.eq(duel:problems(), "")
	end)

	T.it("first person shows the own arms and nothing else of the body", function()
		local duel = Duel.new({ distance = 40 })
		duel.a.player.client.core.zoom = 0.5
		duel:run(0.2)
		local model = duel.a.modules.Own.Body.Model
		T.eq(model:FindFirstChild("RightHand").LocalTransparencyModifier, 0)
		T.eq(model:FindFirstChild("Head").LocalTransparencyModifier, 1)
		duel.a.player.client.core.zoom = 12
		duel:run(0.2)
		T.eq(model:FindFirstChild("Head").LocalTransparencyModifier, 0)
		T.eq(model:FindFirstChild("RightHand").LocalTransparencyModifier, 0)
	end)

	T.it("a blow shakes the picture and never turns the aim", function()
		local duel = Duel.new({ ping = 0.08, distance = 5 })
		local still = camera(duel).CFrame
		duel.a:script("0.1 M1:2.2")
		local most, turned = 0, 0
		for _ = 1, 150 do
			duel:run(FRAME)
			local now = camera(duel).CFrame
			local away = duel.a.own[#duel.a.own].at.Z
			most = math.max(most, math.abs(now.Position.X - still.Position.X))
			turned = math.max(turned, math.deg(math.acos(math.min(1, now.LookVector:Dot(still.LookVector)))))
			T.truthy(away > -4, "walked off")
		end
		T.truthy(most > 0.05, `hardly shakes: {most}`)
		T.truthy(most < 0.6, `too much: {most}`)
		T.near(turned, 0, 0.1, "degrees the aim was turned")
		duel:run(0.6)
		T.near(camera(duel).CFrame.Position.X, still.Position.X, 0.05, "rest")
	end)

	T.it("a sprint and a front dash widen the view, and it comes back", function()
		local duel = Duel.new({ distance = 200, lock = true })
		local plain = camera(duel).FieldOfView
		duel.a:script("0.1 W:1.5, 0.9 Q")
		duel:run(0.85)
		T.near(camera(duel).FieldOfView, plain + Feel.Camera.SprintFov, 0.5)
		duel:run(0.13)
		T.truthy(camera(duel).FieldOfView > plain + Feel.Camera.SprintFov + 1, "no push from the dash")
		duel:run(1.6)
		T.near(camera(duel).FieldOfView, plain, 0.2)
	end)
end
