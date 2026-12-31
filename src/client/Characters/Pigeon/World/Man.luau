--!strict
--[[
	Man: he sits on the bench, as high as a church, in a good coat, and feeds the birds. He has no idea what goes on down there. Every
	few seconds his hand goes into the bag and comes out again, and it rains bread. Nobody in particular: hat, beard, scarf.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local RunService = game:GetService("RunService")

type Plain = (kind: Build.Shape, size: Vector3, at: CFrame, color: Color3, glows: boolean?) -> BasePart

local COAT, COAT_DARK = Color3.fromRGB(98, 84, 74), Color3.fromRGB(76, 66, 60)
local TROUSER, SHOE = Color3.fromRGB(70, 78, 98), Color3.fromRGB(62, 44, 38)
local SKIN, BEARD = Color3.fromRGB(222, 172, 140), Color3.fromRGB(226, 224, 220)
local HAT, SCARF, BAG = Color3.fromRGB(64, 72, 70), Color3.fromRGB(186, 74, 62), Color3.fromRGB(206, 164, 108)
local EVERY, GIVES = 5.5, 2.6 -- seconds from one handful to the next, and when in it he lets go
local CRUMBS = 7

local Man = {}

-- The hand, from the bag to far out over his knee and back. t: seconds since it left the bag.
local function handAt(t: number): Vector3
	local out = math.clamp((t - 1.2) / 1.2, 0, 1) - math.clamp((t - 3.4) / 1.4, 0, 1)
	local u = out * out * (3 - 2 * out)
	return Vector3.new(9 + 8 * u, 38 + 9 * math.sin(u * math.pi * 0.7), -53 + 14 * u)
end

function Man.build(plain: Plain, center: CFrame, maid: ClientTypes.Maid)
	local function on(
		kind: Build.Shape,
		x: number,
		y: number,
		z: number,
		size: Vector3,
		color: Color3,
		turn: CFrame?
	): BasePart
		return plain(kind, size, CFrame.new(x, y, z) * (turn or CFrame.identity), color)
	end
	for _, side in { -1, 1 } do
		on("Ball", side * 8.5, 3.6, -51, Vector3.new(9, 9, 19), SHOE)
		on("Block", side * 8.5, 0.7, -51, Vector3.new(8.6, 1.4, 18), COAT_DARK)
		on("Block", side * 8, 16, -54, Vector3.new(7.6, 24, 8), TROUSER)
		on("Ball", side * 8, 28, -53, Vector3.new(9.4, 9.6, 10), TROUSER)
		on("Block", side * 7.6, 29, -62, Vector3.new(8.6, 8.4, 19), TROUSER)
		on("Block", side * 6.4, 26, -53, Vector3.new(12, 17, 3), COAT, Build.turn(-4, side * -7, 0)) -- the skirts of the coat
	end
	on("Ball", 0, 41, -65, Vector3.new(29, 34, 21), COAT)
	on("Ball", 0, 49, -65, Vector3.new(31, 16, 18), COAT) -- shoulders
	on("Block", 0, 42, -55.4, Vector3.new(1.4, 20, 1.6), COAT_DARK)
	for i = 0, 2 do
		on("Ball", 2.6, 35 + i * 6, -54.6, Vector3.one * 1.7, SHOE)
	end
	on("Ball", 0, 56.6, -63, Vector3.new(17, 7, 15), SCARF)
	on("Block", -4, 48, -54.6, Vector3.new(4.6, 14, 2), SCARF, Build.turn(-6, 0, 5))
	-- The head, bent over them
	on("Ball", 0, 66, -61, Vector3.new(14, 16, 14), SKIN)
	on("Ball", 0, 60.6, -56.4, Vector3.new(12, 11, 8), BEARD)
	on("Ball", 0, 65.6, -53.4, Vector3.new(3.4, 3.8, 3.6), SKIN)
	for _, side in { -1, 1 } do
		on("Block", side * 3.3, 67.8, -54.4, Vector3.new(2.6, 0.5, 0.8), SHOE, Build.turn(0, 0, side * -8)) -- his eyes smile
		on("Block", side * 3.4, 69.8, -54.4, Vector3.new(3.8, 1, 1), BEARD, Build.turn(0, 0, side * -6))
		on("Ball", side * 7, 65.6, -61, Vector3.new(2, 4, 3), SKIN)
	end
	on("Cylinder", 0, 72.6, -60.6, Vector3.new(1.6, 25, 25), HAT, Build.turn(5, 0, 90))
	on("Cylinder", 0, 78, -61.2, Vector3.new(11, 15, 15), HAT, Build.turn(0, 0, 90))
	on("Cylinder", 0, 74.6, -61, Vector3.new(2.4, 15.4, 15.4), SCARF, Build.turn(0, 0, 90))
	-- The left arm holds the bag.
	on("Block", -15, 43, -61, Vector3.new(7, 17, 8), COAT, Build.turn(24, 0, -10))
	on("Block", -12.6, 34.6, -54, Vector3.new(6.6, 7, 15), COAT, Build.turn(-6, -28, 0))
	on("Ball", -7, 35.6, -47.6, Vector3.new(6, 6, 6), SKIN)
	on("Block", 1, 37, -50, Vector3.new(11, 12, 8), BAG)
	on("Block", 1, 43.2, -50, Vector3.new(10, 0.8, 7), COAT_DARK)
	-- The right one does the work.
	local upper = on("Block", 0, 0, 0, Vector3.new(7, 7, 18), COAT)
	local lower = on("Block", 0, 0, 0, Vector3.new(6.4, 6.4, 18), COAT)
	local palm = on("Ball", 0, 0, 0, Vector3.new(6.4, 5, 6.4), SKIN)
	local fingers = on("Block", 0, 0, 0, Vector3.new(5, 2, 4.4), SKIN)
	local moving, frames = { upper, lower, palm, fingers } :: { BasePart }, {}
	local shoulder = Vector3.new(14, 50, -64)
	local began, gave = os.clock(), -1
	maid:Connect(RunService.RenderStepped, function()
		local now = os.clock() - began
		local t = now % EVERY
		local hand = handAt(t)
		local elbow = (shoulder + hand) / 2 + Vector3.new(5, -7, -2)
		frames[1] = center * CFrame.lookAt((shoulder + elbow) / 2, elbow)
		frames[2] = center * CFrame.lookAt((elbow + hand) / 2, hand)
		frames[3] = center * CFrame.new(hand)
		frames[4] = center * CFrame.new(hand + Vector3.new(0, -1.4, 3.6)) * CFrame.Angles(0.3, 0, 0)
		workspace:BulkMoveTo(moving, frames, Enum.BulkMoveMode.FireCFrameChanged)
		local round = math.floor(now / EVERY)
		if t >= GIVES and gave ~= round then
			gave = round
			for i = 1, CRUMBS do
				Paper.throw({
					At = center * (hand + Vector3.new(i - 4, -2, 3)),
					Velocity = center:VectorToWorldSpace(Vector3.new((i - 4) * 3.4, 8, 14 + (i % 3) * 9)),
					Size = Vector3.new(1.5, 1.1, 1.3) * (0.7 + (i % 3) * 0.25),
					Color = if i % 3 == 0 then Look.Crust else Look.Crumb,
					Flutter = 0.1,
					Floor = center.Position.Y,
					Rest = 3,
				})
			end
		end
	end)
end

return Man
