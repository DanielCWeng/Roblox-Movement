--!strict
-- The kiosk on the main platform: papers, sugar, bad news. It breaks like everything made of matchwood.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local WIDE, DEEP = 11, 5
local STRIPES = 6
local MAGAZINES = { "Sky-", "Walnut", "Brass", "Walnut", "Flag--", "Walnut", "Felt+", "Walnut", "Ink+" }

-- Side by side on one part, `count` of them, the paints in turn.
local function stripes(part: BasePart, face: Enum.NormalId, count: number, paints: { string })
	local gui = Signs.canvas(part, face, 10, "Stripes")
	for i = 1, count do
		local one = Instance.new("Frame")
		one.BorderSizePixel = 0
		one.BackgroundColor3 = Paint.color(paints[(i - 1) % #paints + 1])
		one.Position = UDim2.fromScale((i - 1) / count, 0)
		one.Size = UDim2.fromScale(1 / count, 1)
		one.Parent = gui
	end
end

return function(bench: Bench.Bench, id: string)
	local own = bench:breakable({ Id = id, Strength = 1, Look = "Wood" })
	own:stand(WIDE, 3.78, DEEP - 1, 0, 0, -0.3, "Felt-", { Shadow = false })
	own:stand(WIDE + 0.4, 0.4, DEEP - 0.6, 0, 3.4, -0.3, "Maple", { Drawn = true, Shadow = false })
	own:stand(WIDE, 9, 0.5, 0, 0, DEEP / 2 - 0.4, "Walnut")
	for side = -1, 1, 2 do
		own:stand(0.5, 9.4, 0.5, side * (WIDE / 2 - 0.3), 0, -2.2, "Walnut-", DRAWN)
	end
	-- An awning like the one of the café, and the name of the paper on it.
	local awning = own:block(
		Vector3.new(WIDE + 0.1, 0.3, 4.4),
		CFrame.new(0, 10, -1.6) * CFrame.Angles(math.rad(-16), 0, 0),
		"Felt",
		DRAWN
	)
	for _, face in { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Bottom } do
		stripes(awning, face, STRIPES, { "Ivory", "Felt" })
	end
	local name = own:stand(WIDE + 0.4, 1.9, 0.4, 0, 10.6, 0.4, "Ebony", DRAWN)
	Signs.write(name, Enum.NormalId.Front, "THE DAILY BLUNDER", { Color = "Lamp", Glow = true, Fill = 0.8 })
	-- Papers on the counter, magazines on the wall.
	local sheet = own:block(
		Vector3.new(3.4, 2.6, 0.2),
		CFrame.new(-2.4, 5, -2) * CFrame.Angles(math.rad(-18), 0, 0),
		"Ivory",
		DRAWN
	)
	Signs.write(sheet, Enum.NormalId.Front, "KING MOVES\nONE SQUARE", { Lines = 2, Fill = 0.8 })
	own:stand(2.4, 0.7, 2, 1.2, 3.8, -0.8, "Ivory-", DRAWN)
	own:stand(2.3, 0.5, 1.9, 1.3, 4.5, -0.8, "Ivory+", DRAWN)
	local rack = own:stand(9.5, 2, 0.15, 0, 5.6, 1.7, "Walnut", DRAWN)
	stripes(rack, Enum.NormalId.Front, #MAGAZINES, MAGAZINES)
	-- A lamp over the counter and a jar.
	own:stand(4, 0.3, 0.5, 0, 9, -1, "Lamp", { Drawn = true, Shadow = false, Material = Enum.Material.Neon })
	own:disc(
		1.1,
		1.4,
		CFrame.new(3.9, 4.5, -1),
		"Sky",
		{ Drawn = true, Transparency = 0.4, Material = Enum.Material.Glass }
	)
end
