--!strict
-- What several of its scenes need: friends, bread, a sign, and the light of the shots.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Flock = require("../Flock")
local Look = require("../Look")
local Tail = require("../Tail")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local PIXELS = 60 -- of a sign, per stud

local Props = {}

Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
-- Its shots on the map: a bright morning. It has always just won.
Props.Morning = {
	Brightness = 0.01,
	Contrast = 0.16,
	Saturation = 0.08,
	TintColor = Color3.fromRGB(255, 246, 230),
}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Props.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

function Props.part(stage: Stage, kind: Build.Shape, size: Vector3, color: Color3, glows: boolean?): BasePart
	local part = Build.part(kind, size, CFrame.new(0, -400, 0), color, {
		Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic,
		Anchored = true,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return part
end

function Props.put(stage: Stage, model: Model): Model
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

-- Friends for one shot. `each` says for every bird and moment where it is, in the scene's coordinates; nil: not there.
function Props.friends(
	stage: Stage,
	count: number,
	size: number,
	kind: Flock.Kind,
	each: (i: number, t: number) -> (CFrame?, number?, number?)
)
	local flock = Flock.new(count, size, kind, stage.Folder)
	stage.Maid:Add(flock.Give)
	stage:Each(function(t)
		for i = 1, count do
			local at, wings, nod = each(i, t)
			if at then
				flock.Put(i, stage.Origin * at, wings, nod)
			else
				flock.Hide(i)
			end
		end
		flock.Show()
	end)
end

-- Its double has nobody who moves the tail. spread: 0 to 1, lift: degrees; or what they are at each time.
function Props.tail(stage: Stage, how: (t: number) -> (number, number))
	local own = stage.Cast[1]
	if not (stage.Close and own and own.Character.Id == "Pigeon") then
		return
	end
	stage:After(function(t)
		Tail.lay(own.Model, how(t))
	end)
end

function Props.feathers(stage: Stage, middle: Vector3, wind: Vector3, at: number?)
	Air.motes(stage, middle, Vector3.new(14, 9, 14), {
		Color = Look.Pale,
		Count = 26,
		Size = 0.22,
		Wind = wind,
		At = at,
	})
end

-- Words on both sides of a board. Front looks along -z.
function Props.sign(stage: Stage, size: Vector3, front: string, back: string): BasePart
	local board = Props.part(stage, "Block", size, Look.Paper)
	for face, words in { [Enum.NormalId.Front] = front, [Enum.NormalId.Back] = back } :: { [Enum.NormalId]: string } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(size.X * PIXELS, size.Y * PIXELS)
		gui.LightInfluence = 0
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(0.9, 0.84)
		label.Position = UDim2.fromScale(0.05, 0.08)
		label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
		label.Text = words
		label.TextScaled = true
		label.TextColor3 = Look.Ink
		label.Parent = gui
		gui.Parent = board
	end
	return board
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			act(index)
		end
	end
end

return Props
