--!strict
-- Black is white for a moment: paper behind them, and everybody in the scene cut out of black.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local Silhouettes = {}

function Silhouettes.new(stage: Stage): (on: boolean) -> ()
	local sheets = {}
	for _, one in
		{
			{ Size = Vector3.new(0.4, 60, 90), At = CFrame.new(-7, 10, -14) },
			{ Size = Vector3.new(60, 0.4, 90), At = CFrame.new(20, -0.05, -14) },
		}
	do
		local sheet = Build.part("Block", one.Size, Pool.Away, Look.White, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		sheet.Parent = stage.Folder
		stage.Maid:Add(sheet)
		table.insert(sheets, { Part = sheet, At = stage.Origin * one.At })
	end
	local painted: { { Part: BasePart, Color: Color3, Material: Enum.Material } } = {}
	for _, body in stage.Cast :: { [number]: Body } do
		for _, part in body.Model:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(painted, { Part = part, Color = part.Color, Material = part.Material })
			end
		end
	end
	local was: boolean?
	return function(on)
		if on == was then
			return
		end
		was = on
		for _, sheet in sheets do
			sheet.Part.CFrame = if on then sheet.At else Pool.Away
		end
		for _, one in painted do
			one.Part.Color = if on then Color3.new() else one.Color
			one.Part.Material = if on then Enum.Material.SmoothPlastic else one.Material
		end
	end
end

return Silhouettes
