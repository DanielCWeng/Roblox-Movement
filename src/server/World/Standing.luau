--!strict
--[[
	Standing: chess pieces that stand on the map. Owner: MAP. The outlines are the game's own (client/Model/Pieces, so that
	every rook is the same rook); here they are nailed down and get a body one can lean on.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Pieces = require("@game/StarterPlayer/StarterPlayerScripts/Client/Model/Pieces")

export type Stand = {
	Detail: number?, -- under 0.5: fewer parts
	Solid: boolean?, -- default true
	Trim: string?,
}

-- How wide the body one bumps into is, as a share of the height.
local BODY: { [string]: number } = { Pawn = 0.4, Knight = 0.44, Bishop = 0.36, Rook = 0.46, Queen = 0.34, King = 0.33 }

local Standing = {}

-- at: under the middle of its foot. A knight looks to -z.
function Standing.piece(bench: Bench.Bench, kind: string, height: number, at: CFrame, paint: string, options: Stand?)
	local o: Stand = options or {}
	local model = Pieces.piece(kind, height, {
		Color = Paint.color(paint),
		Trim = if o.Trim then Paint.color(o.Trim) else nil,
		Detail = o.Detail,
	})
	model:PivotTo(bench:world(at))
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item ~= model.PrimaryPart then
			for _, weld in item:GetChildren() do
				if weld:IsA("Weld") then
					weld:Destroy()
				end
			end
			item.Anchored = true
			item.CastShadow = height >= 2
			item.Parent = bench.Folder
		end
	end
	model:Destroy()
	if o.Solid ~= false then
		bench:disc(
			height * BODY[kind],
			height * 0.98,
			at * CFrame.new(0, height * 0.49, 0),
			paint,
			{ Hidden = true, Name = "Body" }
		)
	end
end

return Standing
