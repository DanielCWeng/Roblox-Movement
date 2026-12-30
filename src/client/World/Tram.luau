--!strict
-- Tram: the Rook Express itself, a rook that lies down to run. Owner: MAP. Its roof is flat, and one can stand on it.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local PLAN = Config.Place.Express
local ROOF = 1.4
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local BODY: Bench.Options = { Drawn = true, Shadow = true, Material = Enum.Material.SmoothPlastic }
local GLOW: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.Neon }

local Tram = {}

-- It runs towards -z. The pivot lies in its middle on the rails.
function Tram.build(): Model
	local model = Instance.new("Model")
	model.Name = "RookExpress"
	local bench = Bench.new(model, CFrame.identity, 1)
	local half = PLAN.Length / 2
	local wide = PLAN.HalfWidth * 2
	local high = PLAN.Height

	-- Chassis and wheels.
	bench:stand(wide - 3, 1.4, PLAN.Length - 4, 0, 1.2, 0, "Ebony", BODY)
	for _, z in { -10, -4.6, 4.6, 10 } do
		for side = -1, 1, 2 do
			bench:rod(3, Vector3.new(side * 3, 1.6, z), Vector3.new(side * 4.4, 1.6, z), "Brass-", DRAWN)
			bench:rod(1, Vector3.new(side * 4.2, 1.6, z), Vector3.new(side * 4.7, 1.6, z), "Brass+", DRAWN)
		end
	end

	-- The trunk of the rook, with windows.
	bench:stand(wide - 1.6, high - ROOF - 2.6, PLAN.Length - 9, 0, 2.6, 1, "Ivory", BODY)
	bench:stand(wide - 1.2, 0.7, PLAN.Length - 9, 0, 3.4, 1, "Brass", DRAWN)
	bench:stand(wide - 1.2, 0.7, PLAN.Length - 9, 0, high - ROOF - 1.4, 1, "Brass", DRAWN)
	for i = -2, 2 do
		bench:stand(wide - 1.3, 4, 2.7, 0, 6, 1 + i * 3.7, "Walnut-", DRAWN)
		bench:stand(wide - 1.2, 3.4, 2.1, 0, 6.3, 1 + i * 3.7, "Lamp", GLOW)
	end

	-- Its foot is behind, its crown in front.
	for i, ring in { { 13.6, 1.6, "Ivory" }, { 12.6, 1, "Brass" }, { 12, 1.4, "Ivory-" } } :: { { any } } do
		local z = half - (i - 1) * 1.5
		bench:rod(
			ring[1],
			Vector3.new(0, high / 2 + 0.3, z),
			Vector3.new(0, high / 2 + 0.3, z - ring[2]),
			ring[3],
			BODY
		)
	end
	local neck = -half + 5
	bench:rod(11.4, Vector3.new(0, high / 2 + 0.3, neck + 2), Vector3.new(0, high / 2 + 0.3, neck + 1), "Brass", BODY)
	bench:rod(13.4, Vector3.new(0, high / 2 + 0.3, neck + 1), Vector3.new(0, high / 2 + 0.3, neck - 2.6), "Ivory", BODY)
	for i = 0, 7 do
		local turn = CFrame.new(0, high / 2 + 0.3, neck - 3.6) * CFrame.Angles(0, 0, math.rad(i * 45 + 22.5))
		bench:block(Vector3.new(2.9, 2, 2.6), turn * CFrame.new(0, 5.6, 0), "Ivory", BODY)
	end
	bench:rod(
		8,
		Vector3.new(0, high / 2 + 0.3, neck - 2.5),
		Vector3.new(0, high / 2 + 0.3, neck - 2.8),
		"Walnut--",
		DRAWN
	)
	local eye = bench:rod(
		4,
		Vector3.new(0, high / 2 + 0.3, neck - 2.6),
		Vector3.new(0, high / 2 + 0.3, neck - 3.2),
		"Lamp+",
		GLOW
	)
	local beam = Instance.new("SpotLight")
	beam.Face = Enum.NormalId.Right
	beam.Angle = 60
	beam.Range = 60
	beam.Brightness = 3
	beam.Color = eye.Color
	beam.Parent = eye
	local name = bench:stand(9, 1.5, 0.3, 0, high - ROOF - 1.8, neck - 5, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "EXPRESS", { Color = "Lamp", Glow = true, Fill = 0.8 })

	-- The only thing on it one can touch: whoever stands before it meets the server's answer, not a wall.
	bench:stand(wide, ROOF, PLAN.Length - 2, 0, high - ROOF, 0, "Walnut", { Name = "Roof", Shadow = true })
	bench:stand(wide + 0.6, 0.5, PLAN.Length - 1.4, 0, high - ROOF - 0.3, 0, "Brass", DRAWN)
	model.WorldPivot = CFrame.identity
	return model
end

return Tram
