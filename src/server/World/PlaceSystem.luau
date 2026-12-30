--!strict
-- PlaceSystem: builds the map when the server starts. Owner: MAP. For now: a floor and the big board, nothing else.

local Config = require("@game/ReplicatedStorage/Shared/Config")

local function floor(name: string, size: Vector3, top: CFrame, color: { number }, parent: Instance)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = top * CFrame.new(0, -size.Y / 2, 0)
	part.Color = Color3.fromRGB(color[1], color[2], color[3])
	part.Material = Enum.Material.WoodPlanks
	part.TopSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
end

return {
	init = function()
		local place, colors = Config.Place, Config.Art.Colors
		local folder = Instance.new("Folder")
		folder.Name = "Place"

		local width = place.Table.HalfSize * 2
		floor("Table", Vector3.new(width, 4, width), CFrame.new(0, -0.1, 0), colors.Felt, folder)
		local size = place.Board.SquareSize
		for row = 1, place.Board.Squares do
			for column = 1, place.Board.Squares do
				local x = (column - place.Board.Squares / 2 - 0.5) * size
				local z = (row - place.Board.Squares / 2 - 0.5) * size
				local color = if (row + column) % 2 == 0 then colors.Ivory else colors.Walnut
				floor("Square", Vector3.new(size, 1, size), CFrame.new(x, 0, z), color, folder)
			end
		end
		folder.Parent = workspace
	end,
}
