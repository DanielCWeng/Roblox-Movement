--!strict
--[[
	Shell: the meadow from outside is a hill. Mown in squares like the board inside, daisies on it, a red cottage near the top with
	smoke coming out of its chimney, and on the very top a cow, who goes on eating whatever happens below.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local CowBody = require("../Cow/Body")
local Dome = require("../../../Model/Dome")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Moves = require("../Cow/Moves")
local RunService = game:GetService("RunService")

local MOWN, SHORT = Color3.fromRGB(122, 176, 76), Color3.fromRGB(176, 214, 112)
local RED, WHITE, ROOF = Color3.fromRGB(176, 58, 44), Color3.fromRGB(250, 246, 238), Color3.fromRGB(74, 62, 70)
local DAISIES = 26
local PUFFS = 4
local PUFF_SECONDS = 2.4
local v, at, turn = Vector3.new, CFrame.new, Build.turn

return function(folder: Folder, center: CFrame, radius: number, maid: ClientTypes.Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 5,
		Around = 20,
		Colors = { MOWN, SHORT },
		Gap = 0,
		Material = Enum.Material.Grass,
		Thick = 0.8,
	}, folder)
	dome.Draw(center, 1)
	Look.sound("Birds", center.Position)
	Fx.ring(Fx.down(center.Position + v(0, 1, 0)), radius * 3, 0.3, Look.Brass)
	Fx.dust(center.Position, radius)

	local s = radius / 16
	local function add(size: Vector3, where: CFrame, color: Color3, shape: Build.Shape?): BasePart
		local part = Build.part(shape or "Block", size * s, center * where, color, { Anchored = true, Shadow = false })
		part.Parent = folder
		return part
	end
	-- A place on the hill: degrees round it, degrees up it, studs off it.
	local function slope(around: number, up: number, out: number): CFrame
		local a = math.rad(up)
		return turn(0, around, 0) * at(0, math.sin(a) * (radius + out), -math.cos(a) * (radius + out))
	end
	for i = 1, DAISIES do
		local up = 8 + (i * 17.3) % 58
		add(
			v(0.8, 0.8, 0.3),
			slope(i * 137.5, up, 0.5) * turn(up, 0, i * 30),
			if i % 3 == 0 then Look.Brass elseif i % 3 == 1 then WHITE else Look.Pink
		)
	end
	local home = slope(34, 56, 0) * at(0, 0.6 * s, 0)
	local function house(size: Vector3, where: Vector3, color: Color3, tilt: CFrame?)
		add(size, home * at(where * s) * (tilt or CFrame.identity), color)
	end
	house(v(5, 3.6, 3.6), v(0, 0.4, 0), RED)
	for x = -1, 1, 2 do
		house(v(0.4, 3.6, 0.4), v(2.4 * x, 0.4, -1.7), WHITE)
		house(v(5.8, 0.4, 2.9), v(0, 3, 1.05 * x), ROOF, turn(38 * x, 0, 0))
		house(v(1, 1, 0.2), v(1.3 * x, 0.9, -1.85), Look.Brass)
	end
	house(v(0.9, 2, 0.2), v(0, 0, -1.85), WHITE)
	house(v(0.8, 1.6, 0.8), v(1.5, 4, 0.5), WHITE)
	local puffs = {}
	for i = 1, PUFFS do
		puffs[i] = add(v(1, 1, 1), home, WHITE, "Ball")
	end

	local cow = CowBody.new(folder, maid, { Coat = 2, Bell = true, Cloth = Look.Sky })
	local began = os.clock()
	local top = center * at(0, radius - 0.1, 0)
	local link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		for i, puff in puffs do
			local u = (t / PUFF_SECONDS + i / PUFFS) % 1
			puff.CFrame = center * home * at(v(1.5 + u * 1.4, 5 + u * 5, 0.5) * s)
			puff.Transparency = 0.1 + 0.9 * u * u
		end
		local up = math.max(0, math.sin(t * 1.3)) ^ 2
		cow.Place(top * turn(0, 30 + t * 9, 0), Moves.blend(Moves.Poses.Grazes, Moves.Poses.Rest, up))
	end)
	local function turf(count: number, speed: number)
		local up = CFrame.lookAlong(center.Position + v(0, radius * 0.6, 0), Vector3.yAxis)
		Fx.squares(up, count, speed, Look.Grass)
	end
	maid:Add(function()
		link:Disconnect()
		turf(26, 30)
		Fx.star(center.Position + v(0, radius * 0.5, 0), radius * 0.8, Look.Brass)
		Fx.ring(Fx.down(center.Position + v(0, 0.4, 0)), radius * 2.6, 0.35, Look.Milk)
		Fx.dust(center.Position, radius)
	end)
	return function(share)
		dome.Draw(center, 1, 0.25 + 0.75 * share)
		turf(6, 18)
	end
end
