--!strict
--[[
	Nobody: his domain as one sees it from the street: a cape as high as a house that stands there with nobody in it, and in the dark
	between its collar two eyes that look down at whoever hits it. When the forest is over it falls in on itself.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local RunService = game:GetService("RunService")

local COLUMNS, ROWS = 14, 6
local RISES, SHAKES = 0.5, 0.35 -- seconds
local HIGH = 1.18 -- of the radius of the ball it stands for
local BLINKS = 4.1

local Nobody = {}

-- Half the width at this height, from the hem (0) to the shoulders (1): the ball is inside it all the way up.
local function wideAt(share: number): number
	return 1.03 - 0.5 * share ^ 2.4
end

function Nobody.build(folder: Folder, at: CFrame, radius: number, maid: ClientTypes.Maid): (number) -> ()
	local floor = at * CFrame.new(0, -1, 0)
	local high = radius * HIGH
	local plates: { { Part: BasePart, Column: number, Row: number } } = {}
	local function add(size: Vector3, color: Color3, glows: boolean?): BasePart
		local part = Build.part("Block", size, floor, color, {
			Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	local rowHigh = high / ROWS
	for row = 1, ROWS do
		for column = 1, COLUMNS do
			local around = 2 * radius * wideAt((row - 1) / ROWS) * math.tan(math.pi / COLUMNS)
			local color = if row == 1 then Look.Ember elseif (row + column) % 2 == 0 then Look.Fir else Look.Ink
			table.insert(plates, {
				Part = add(
					Vector3.new(around * 1.05, rowHigh * (if row == 1 then 0.5 else 1.08), 0.7),
					color,
					row == 1
				),
				Column = column,
				Row = row,
			})
		end
	end
	-- What is inside, as far as anybody knows.
	local dark = add(Vector3.new(radius * 0.98, radius * 0.5, radius * 0.98), Look.Ink)
	local collar, eyes = {}, {}
	for side = -1, 1, 2 do
		for i, color in { Look.Fir, Look.Ember } do
			local size = Vector3.new(0.6, radius * 0.56, radius * 0.72)
			table.insert(collar, { Part = add(size, color, i == 2), Side = side, In = (i - 1) * 0.7 })
		end
		table.insert(
			eyes,
			{ Part = add(Vector3.new(radius * 0.14, radius * 0.055, 0.5), Look.Ember, true), Side = side }
		)
	end
	Look.sound("SceneCloth", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Ember)
	Fx.dust(at.Position, radius)
	local began, struck = os.clock(), -math.huge
	maid:Connect(RunService.RenderStepped, function()
		local now = os.clock()
		local t = now - began
		local up = 1 - (1 - math.clamp(t / RISES, 0, 1)) ^ 3
		local shake = math.max(0, 1 - (now - struck) / SHAKES)
		for _, plate in plates do
			local low = (plate.Row - 1) / ROWS
			local turn = (plate.Column + plate.Row % 2 * 0.5) / COLUMNS * math.pi * 2
			local wave = math.sin(t * 2.2 + plate.Column * 1.9) * 0.018 * (1 - low)
				+ shake * math.sin(now * 40 + plate.Column) * 0.03
			local out = radius * (wideAt(low) + wideAt(low + 1 / ROWS)) / 2 * (1 + wave)
			local lean = math.atan2(radius * (wideAt(low) - wideAt(low + 1 / ROWS)), rowHigh)
			local y = if plate.Row == 1 then rowHigh * 0.25 else (plate.Row - 0.5) * rowHigh
			plate.Part.CFrame = floor
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(0, y * up, -out * (1.25 - 0.25 * up))
				* CFrame.Angles(lean, 0, 0)
		end
		local neck = floor * CFrame.new(0, high * up, 0)
		dark.CFrame = neck * CFrame.new(0, radius * 0.1, 0)
		for _, wing in collar do
			wing.Part.CFrame = neck
				* CFrame.new((radius * 0.56 - wing.In) * wing.Side, radius * 0.24, radius * 0.05)
				* Build.turn(0, 0, -15 * wing.Side)
		end
		-- It looks at whoever looks at it.
		local camera = workspace.CurrentCamera
		local way = if camera then Look.flat(camera.CFrame.Position - neck.Position) else Vector3.zAxis
		local face = CFrame.lookAlong(neck.Position + Vector3.new(0, radius * 0.17, 0), way)
		local open = if t % BLINKS < 0.14 or up < 1 then 0.12 else 1 + shake * 0.8
		for _, eye in eyes do
			eye.Part.Size = Vector3.new(radius * 0.14, radius * 0.055 * open, 0.5)
			eye.Part.CFrame = face
				* CFrame.new(radius * 0.17 * eye.Side, 0, -radius * 0.72)
				* Build.turn(0, 0, -8 * eye.Side)
		end
	end)
	maid:Add(function()
		local middle = at.Position + Vector3.new(0, radius * 0.6, 0)
		Look.sound("Voila", at.Position)
		Look.puff(middle, radius * 0.9, 0.7)
		Fx.star(middle, radius * 0.8, Look.Paper)
		Fx.dust(at.Position, radius)
	end)
	return function()
		struck = os.clock()
		Look.sound("SceneCloth", at.Position, { Volume = 0.6, Pitch = 1.4 })
	end
end

return Nobody
