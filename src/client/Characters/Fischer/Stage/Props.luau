--!strict
-- What several of his scenes use: his own clothes and hands, the jacket by itself, the clock beside the chair, plain boards.

local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local Case = require("../Case")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Furniture = require("../Furniture")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")

type Stage = ClientTypes.Stage
type Maid = ClientTypes.Maid

local Props = {}

-- In scenes his hands are empty, and whether he wears the jacket is up to the scene and not to the fight. Only for copies.
function Props.dress(stage: Stage, index: number, jacket: boolean)
	local double = stage.Cast[index]
	if not double or not stage.Close or double.Character.Id ~= "Fischer" then
		return
	end
	double.Model:SetAttribute("Awake", not jacket)
	if jacket then
		Costume.Calm(double)
	else
		Costume.Awaken(double)
	end
	Case.empty(double, stage.Maid)
end

local CLOSER = 5 -- studs

-- Out of a place that isn't on the map: a cut, and from a little closer back to the player's own view. Without this the camera
-- would fly there through the sky.
function Props.cutHome(stage: Stage)
	if stage.Close then
		workspace.CurrentCamera.CFrame = Camera.own() * CFrame.new(0, 0, -CLOSER)
	end
end

-- The pivot is the collar; it hangs down and looks towards -z.
function Props.jacket(parent: Instance, maid: Maid, cloth: Color3): (at: CFrame) -> ()
	local dark = Build.darker(cloth, 0.22)
	local model = Build.model("Jacket", {
		Build.part("Block", Vector3.new(2.3, 0.34, 0.62), CFrame.new(0, -0.1, 0), cloth),
		Build.part("Block", Vector3.new(2.1, 2.1, 0.3), CFrame.new(0, -1.2, 0.2), cloth),
		Build.part("Block", Vector3.new(0.62, 1.9, 0.44), CFrame.new(-1.24, -1.1, 0.02) * Build.turn(0, 0, -5), dark),
		Build.part("Block", Vector3.new(0.62, 1.9, 0.44), CFrame.new(1.24, -1.1, 0.02) * Build.turn(0, 0, 5), dark),
		Build.part("Block", Vector3.new(0.34, 1.2, 0.1), CFrame.new(-0.46, -0.7, -0.3) * Build.turn(0, 0, -12), dark),
		Build.part("Block", Vector3.new(0.34, 1.2, 0.1), CFrame.new(0.46, -0.7, -0.3) * Build.turn(0, 0, 12), dark),
	})
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	model:PivotTo(Pool.Away)
	model.Parent = parent
	maid:Add(model)
	return function(at)
		model:PivotTo(at)
	end
end

-- A chess clock on a little table: it runs for the one who isn't there.
function Props.clock(parent: Instance, maid: Maid, floor: CFrame)
	local small = Furniture.table(parent, 2.4, 1.9)
	small:PivotTo(floor)
	maid:Add(small)
	local clock = Pieces.prop("Clock", 1.5, { Color = Look.Leather, Trim = Look.Ivory })
	for _, part in clock:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	clock:PivotTo(floor * CFrame.new(0, 2.4, 0))
	clock.Parent = parent
	maid:Add(clock)
end

-- A square of ordinary floor. Returns the function that lays it: share 0 to 1.
function Props.boards(parent: Instance, maid: Maid, wide: number): (middle: CFrame, share: number) -> ()
	local parts = {}
	local count = math.floor(wide / 1 + 0.5)
	for i = 1, count do
		local part = Build.part(
			"Block",
			Vector3.new(0.95, 0.12, wide),
			Pool.Away,
			Look.Wood:Lerp(Look.Ink, (i * 7 % 5) * 0.05),
			{
				Material = Enum.Material.WoodPlanks,
				Anchored = true,
				Shadow = false,
			}
		)
		part.Parent = parent
		maid:Add(part)
		parts[i] = part
	end
	return function(middle, share)
		for i, part in parts do
			local x = i - (count + 1) / 2
			local own = Look.smooth(share * 1.6 - math.abs(x) / count * 1.2)
			part.CFrame = if own <= 0 then Pool.Away else middle * CFrame.new(x, -0.04 + 0.07 * own, 0)
			part.Size = Vector3.new(0.95, 0.12, math.max(0.1, wide * own))
		end
	end
end

return Props
