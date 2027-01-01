--!strict
--[[
	Cabinet: the display case where every character stands at once, for the very first choice. Each figure stands on a shelf
	exactly where the screen wants it; the chosen one comes forward under a light. Only on this client, far above the table,
	built one figure per frame and gone afterwards. The shelf of the character select, one at a time: Shared/Booth.
]]

local RunService = game:GetService("RunService")

local Animator = require("../../Anim/Animator")
local Build = require("../../Model/Build")
local Camera = require("../../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Costumes = require("../../Model/Costumes")
local Light = require("../../Scenes/Light")
local Look = require("../Kit/Look")
local MovePlayer = require("../../Moves/MovePlayer")
local Sounds = require("../../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

-- Where somebody's feet are in the picture, how much room there is above them, and how much of the edge of their shelf one
-- sees below: real pixels of the whole screen.
export type Cell = { X: number, Feet: number, Width: number, Height: number, Edge: number }

type Member = { Model: Model, Body: ClientTypes.Body, Aside: number }
type Figure = { Members: { Member }, Forward: number, Cell: Cell }

export type Cabinet = {
	arrange: (Cabinet, cells: { [string]: Cell }) -> (),
	choose: (Cabinet, character: string?) -> (),
	close: (Cabinet) -> (),
}

local ORIGIN = CFrame.new(0, 2600, -4000)
local OWNER = "Cabinet"
local RULES = Look.Cabinet
local FEET = 3 -- from the floor to the middle of a body
local LIGHTING = {
	Ambient = Color3.fromRGB(128, 112, 102),
	OutdoorAmbient = Color3.fromRGB(128, 112, 102),
	Brightness = 2.2,
	ClockTime = 15.2,
	Atmosphere = false,
}

local Cabinet = {}
Cabinet.__index = Cabinet

local function color(name: string): Color3
	return Build.rgb((Config.Art.Colors :: any)[name])
end

-- order: who is put up first.
function Cabinet.open(order: { string }): Cabinet
	local maid = Trove.new() :: any
	local folder = Instance.new("Folder")
	folder.Name = OWNER
	folder.Parent = workspace
	maid:Add(folder)
	local self: any = setmetatable({
		Folder = folder,
		Maid = maid,
		Figures = {} :: { [string]: Figure },
		Cells = {} :: { [string]: Cell },
		Chosen = nil,
		Distance = 60,
		HasCamera = false,
		Arranged = "",
	}, Cabinet)
	local lamp = Instance.new("SpotLight")
	lamp.Angle, lamp.Range, lamp.Brightness = 50, 30, 0
	lamp.Color = Color3.fromRGB(255, 226, 178)
	self.Lamp = lamp
	self.LampStand = Build.part("Block", Vector3.one, ORIGIN, color("Brass"), { Anchored = true, Transparency = 1 })
	lamp.Parent = self.LampStand
	self.LampStand.Parent = folder
	self.Shelves = Instance.new("Folder")
	self.Shelves.Name = "Shelves"
	self.Shelves.Parent = folder
	Light.push(OWNER, LIGHTING)
	Sounds.music("Select", "Select", 2)
	maid:Add(task.spawn(function()
		for _, id in order do
			self:_put(id)
			task.wait()
		end
	end))
	maid:Connect(RunService.RenderStepped, function(dt: number)
		self:_step(dt)
	end)
	return self
end

function Cabinet._put(self: any, id: string)
	local members: { Member } = {}
	local beside = Characters.get(id).Beside -- a character who is two
	for i = 1, if beside then 2 else 1 do
		local model = Costumes.mannequin(id)
		if i == 2 then
			model:SetAttribute("Style", beside)
		end
		model.Parent = self.Folder
		local body = MovePlayer.figure(model, id)
		local aside = if beside then (i * 2 - 3) * RULES.Beside else 0
		table.insert(members, { Model = model, Body = body, Aside = aside })
		Animator.play(body, "Portrait", "Stance", { FadeSeconds = 0, Hold = true, Mirror = i == 2 })
	end
	local figure: Figure = { Members = members, Forward = 0, Cell = self.Cells[id] }
	self.Figures[id] = figure
	self:_stand(figure)
end

-- How many studs a pixel is wide at the shelves.
function Cabinet._scale(self: any): number
	local high = math.max(workspace.CurrentCamera.ViewportSize.Y, 1)
	return 2 * self.Distance * math.tan(math.rad(RULES.Fov / 2)) / high
end

-- A place on the shelves, from one in the picture. The eye is at +z and looks straight ahead.
function Cabinet._at(self: any, x: number, y: number): Vector3
	local size, scale = workspace.CurrentCamera.ViewportSize, self:_scale()
	return Vector3.new((x - size.X / 2) * scale, (size.Y / 2 - y) * scale, 0)
end

-- Coming forward they stay on the line to the eye, so that they grow where they stand.
function Cabinet._stand(self: any, figure: Figure)
	local cell = figure.Cell
	if not cell then
		return
	end
	local eye = Vector3.zAxis * self.Distance
	local feet = self:_at(cell.X, cell.Feet):Lerp(eye, figure.Forward * RULES.Nearer)
	for _, member in figure.Members do
		member.Model:PivotTo(
			ORIGIN * CFrame.new(feet + Vector3.new(member.Aside, FEET, 0)) * CFrame.Angles(0, math.pi, 0)
		)
	end
end

-- The wall behind, and a board with a brass edge under every row.
function Cabinet._shelves(self: any, rows: { [number]: number })
	self.Shelves:ClearAllChildren()
	local size = workspace.CurrentCamera.ViewportSize
	local scale = self:_scale()
	local wide = size.X * scale * 1.3
	local high = size.Y * scale * 1.3
	local function block(at: Vector3, box: Vector3, tint: string, material: Enum.Material)
		local part = Build.part("Block", box, ORIGIN * CFrame.new(at), color(tint), {
			Anchored = true,
			Material = material,
			Shadow = false,
		})
		part.Parent = self.Shelves
	end
	block(Vector3.new(0, 0, -5), Vector3.new(wide, high, 0.4), "Felt", Enum.Material.Fabric)
	for feet, edge in rows do
		local thick = edge * scale
		local y = self:_at(0, feet).Y - thick / 2
		block(Vector3.new(0, y, -1.4), Vector3.new(wide, thick, 6.6), "Walnut", Enum.Material.Wood)
		block(Vector3.new(0, y, 2), Vector3.new(wide, thick, 0.3), "Brass", Enum.Material.Metal)
	end
end

-- Where everybody stands now. Asked every frame; something happens only when it is new.
function Cabinet.arrange(self: any, cells: { [string]: Cell })
	local size = workspace.CurrentCamera.ViewportSize
	local names = { `{size.X}x{size.Y}` }
	local scale = 0
	for _, cell in cells do
		scale = math.max(scale, RULES.High / cell.Height, RULES.Wide / cell.Width)
		table.insert(names, `{cell.X}/{cell.Feet}/{cell.Width}/{cell.Height}`)
	end
	table.sort(names)
	local arranged = table.concat(names, " ")
	if arranged == self.Arranged then
		return
	end
	self.Arranged = arranged
	self.Distance = scale * size.Y / 2 / math.tan(math.rad(RULES.Fov / 2))
	self.Cells = cells
	local rows = {}
	for _, cell in cells do
		rows[cell.Feet] = cell.Edge
	end
	self:_shelves(rows)
	for id, figure in self.Figures do
		figure.Cell = cells[id]
		self:_stand(figure)
	end
end

function Cabinet.choose(self: any, character: string?)
	self.Chosen = character
end

function Cabinet._step(self: any, dt: number)
	if not self.HasCamera and not Camera.isTaken() then
		Camera.take(OWNER)
		self.HasCamera = true
	end
	if self.HasCamera then
		local camera = workspace.CurrentCamera
		camera.FieldOfView = RULES.Fov
		camera.CFrame = ORIGIN * CFrame.new(0, 0, self.Distance)
	end
	for id, figure in self.Figures do
		local goal = if id == self.Chosen then 1 else 0
		if math.abs(goal - figure.Forward) > 0.001 then
			figure.Forward += (goal - figure.Forward) * math.min(1, dt * 9)
			self:_stand(figure)
		end
	end
	local chosen: Cell? = self.Chosen and self.Cells[self.Chosen]
	self.Lamp.Brightness = if chosen then RULES.Lamp else 0
	if chosen then
		local at = self:_at(chosen.X, chosen.Feet) + Vector3.new(0, FEET, 0)
		self.LampStand.CFrame = ORIGIN * CFrame.lookAt(at + Vector3.new(0, 7, 14), at)
	end
end

function Cabinet.close(self: any)
	if self.HasCamera then
		Camera.give(OWNER, 0)
	end
	Light.pop(OWNER)
	Sounds.music("Select", nil, nil)
	self.Maid:Clean()
end

return Cabinet
