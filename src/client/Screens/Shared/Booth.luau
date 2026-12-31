--!strict
--[[
	Booth: the shelf under the lamp where the figures stand: character select and the shop's mirror. Only on this client,
	far above the table, built when it is needed and gone afterwards.

	It takes the camera, unless somebody else still has it; then it waits.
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
local Mine = require("./Mine")
local MovePlayer = require("../../Moves/MovePlayer")
local Pieces = require("../../Model/Pieces")
local PlugIns = require("../../Characters")
local Sounds = require("../../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

-- Second: whoever stands beside them, for a character who is two (Beside in the data).
export type Figure = { Id: string, Model: Model, Body: ClientTypes.Body, Second: Figure? }

export type Booth = {
	Folder: Folder,
	Figures: { [string]: Figure },
	choose: (Booth, character: string, pose: string?) -> (),
	-- beside: studs to the right of the figure that should be in the middle of it all, instead of the figure
	aim: (Booth, x: number, y: number, distance: number, beside: number?) -> (),
	preview: (Booth, moveId: string) -> (),
	-- Lets the chosen one do something that goes on until the next thing; nil: stop
	act: (Booth, begin: ((body: ClientTypes.Body) -> (() -> ())?)?) -> (),
	dress: (Booth, character: string, colors: string) -> (), -- id of Config.Goods, "" for their own
	close: (Booth) -> (),
}

local ORIGIN = CFrame.new(0, 2600, 4000)
local OWNER = "Booth"
local STEP = Look.Booth.Between
local FEET = 3 -- from the floor to the middle of a body
local BLEND_SECONDS = 0.35
local SECOND_BACK = 0.9 -- studs behind, as long as they aren't chosen; then both stand in one line
local SECOND_AWAY, SECOND_NEAR = 3.7, 1.1 -- studs beside, when chosen and when not

local LIGHTING = {
	Ambient = Color3.fromRGB(116, 100, 92),
	OutdoorAmbient = Color3.fromRGB(116, 100, 92),
	Brightness = 2.2,
	ClockTime = 15.2,
	Atmosphere = false,
}

local random = Random.new()

local Booth = {}
Booth.__index = Booth

local function color(name: string): Color3
	return Build.rgb((Config.Art.Colors :: any)[name])
end

local function scenery(folder: Folder, count: number)
	local wide = count * STEP + 16
	local walnut, maple, felt, brass, ebony =
		color("Walnut"), color("Maple"), color("Felt"), color("Brass"), color("Ebony")
	local function block(x: number, y: number, z: number, size: Vector3, tint: Color3, material: Enum.Material?)
		local part = Build.part("Block", size, ORIGIN * CFrame.new(x, y, z), tint, {
			Anchored = true,
			Material = material or Enum.Material.Wood,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	-- The board they stand on: a row of squares, a brass edge, the front of the shelf.
	for i = 0, math.ceil(wide / STEP) do
		for row = 0, 2 do
			local dark = (i + row) % 2 == 0
			block(
				-wide / 2 + i * STEP,
				-0.5,
				-4 + row * STEP,
				Vector3.new(STEP - 0.05, 1, STEP - 0.05),
				if dark then walnut else maple
			)
		end
	end
	block(0, -0.45, 8.5, Vector3.new(wide + STEP, 0.7, 0.4), brass, Enum.Material.Metal)
	block(0, -14, 8.2, Vector3.new(wide + 60, 26.4, 0.6), ebony)
	-- The wall: felt panels between walnut posts, a rail with the row of pieces above it.
	for i = -1, count do
		local x = (i - (count - 1) / 2) * STEP
		block(x, 9, -7.4, Vector3.new(STEP - 0.9, 17, 0.4), felt, Enum.Material.Fabric)
		block(x + STEP / 2, 9, -7.2, Vector3.new(0.9, 18, 0.9), walnut)
	end
	block(0, 0.7, -7, Vector3.new(wide + 60, 1.4, 1), walnut)
	block(0, 12.6, -6.6, Vector3.new(wide + 60, 0.5, 2.4), walnut)
	block(0, 24, -7.6, Vector3.new(wide + 60, 22, 0.4), ebony)
	block(0, 9, -7.9, Vector3.new(wide + 60, 20, 0.4), walnut)
	for i, kind in { "Rook", "Knight", "Bishop", "Queen", "King", "Bishop", "Knight", "Rook" } do
		local piece = Pieces.piece(kind, 3, { Color = if i % 2 == 0 then maple else color("Ivory"), Trim = brass })
		piece:PivotTo(ORIGIN * CFrame.new((i - 4.5) * STEP * 0.8, 12.9, -6.4))
		for _, part in piece:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		piece.Parent = folder
	end
end

-- The lamp goes wherever the chosen one is.
local function lamp(folder: Folder): BasePart
	local shade = Build.disc(7, 1.2, ORIGIN * CFrame.new(0, 14, 5), color("Brass"), {
		Anchored = true,
		Material = Enum.Material.Metal,
		Shadow = false,
	})
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Left -- a disc lies on its side: this one looks down
	spot.Angle = 75
	spot.Range = 40
	spot.Brightness = 3.2
	spot.Color = Color3.fromRGB(255, 226, 178)
	spot.Shadows = true
	spot.Parent = shade
	shade.Parent = folder
	return shade
end

-- characters: who stands there, from left to right. One is put up per frame, the chosen one first.
function Booth.open(characters: { string }, chosen: string): Booth
	local maid = Trove.new() :: any
	local folder = Instance.new("Folder")
	folder.Name = OWNER
	folder.Parent = workspace
	maid:Add(folder)
	local self: any = setmetatable({
		Folder = folder,
		Figures = {},
		Maid = maid,
		Places = {},
		Forward = {},
		Colors = {},
		Chosen = chosen,
		Aim = { X = 0, Y = 0, Distance = 14, Beside = 0 },
		HasCamera = false,
		Eye = nil,
		Order = characters,
		Closed = false,
	}, Booth)
	scenery(folder, #characters)
	self.Lamp = lamp(folder)
	for i, id in characters do
		self.Places[id] = (i - (#characters + 1) / 2) * STEP
	end
	Light.push(OWNER, LIGHTING)
	Sounds.music("Select", "Select", 2)
	maid:Add(task.spawn(function()
		local order = table.clone(characters)
		table.sort(order, function(a, b)
			return math.abs(self.Places[a] - self.Places[chosen]) < math.abs(self.Places[b] - self.Places[chosen])
		end)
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

function Booth._put(self: any, id: string)
	local model = Costumes.mannequin(id, self.Colors[id] or Mine.worn(`CostumeColors/{id}`))
	self.Forward[id] = self.Forward[id] or (if id == self.Chosen then 1 else 0)
	model.Parent = self.Folder
	local figure: Figure = { Id = id, Model = model, Body = MovePlayer.figure(model, id) }
	local beside = Characters.get(id).Beside
	if beside then
		local second = Costumes.mannequin(id, self.Colors[id] or Mine.worn(`CostumeColors/{id}`))
		second:SetAttribute("Style", beside)
		second.Parent = self.Folder
		figure.Second = { Id = id, Model = second, Body = MovePlayer.figure(second, id) }
	end
	self.Figures[id] = figure
	self:_stand(figure)
	if id == self.Chosen then
		self:choose(id, self.Pose)
	end
end

-- How far it has stepped forward: 0 to 1. They look at the player, which is +z here.
function Booth._place(self: any, id: string, forward: number): CFrame
	return ORIGIN * CFrame.new(self.Places[id], FEET, forward * Look.Booth.Forward) * CFrame.Angles(0, math.pi, 0)
end

function Booth._stand(self: any, figure: Figure)
	local forward = self.Forward[figure.Id]
	local place = self:_place(figure.Id, forward)
	figure.Model:PivotTo(place)
	if figure.Second then
		local away = SECOND_NEAR + (SECOND_AWAY - SECOND_NEAR) * forward
		figure.Second.Model:PivotTo(place * CFrame.new(away, 0, SECOND_BACK * (1 - forward)))
	end
end

-- That one steps forward and does its pose.
function Booth.choose(self: any, character: string, pose: string?)
	local before = self.Figures[self.Chosen]
	if self.Chosen ~= character then
		self:act(nil)
	end
	if before and self.Chosen ~= character then
		Animator.stop(before.Body, "Stance", 0.2)
		if before.Second then
			Animator.stop(before.Second.Body, "Stance", 0.2)
		end
	end
	local again = self.Shown == `{character}/{pose}`
	self.Chosen = character
	self.Pose = pose
	local figure = self.Figures[character]
	if figure and not again then
		self.Shown = `{character}/{pose}`
		Animator.play(figure.Body, pose or "Portrait", "Stance", { FadeSeconds = 0.15, Hold = true })
		if figure.Second then
			Animator.play(figure.Second.Body, "Portrait", "Stance", { FadeSeconds = 0.15, Hold = true, Mirror = true })
		end
		-- Who has another portrait, with things around it, is seen in that one now and then.
		local own: ClientTypes.Emotes? = PlugIns.part(character, "Emotes")
		if not pose and own and own.Portrait and random:NextNumber() < Look.Booth.OtherPortraitShare then
			self:act(function(body)
				return MovePlayer.emote(body, "Portrait")
			end)
		end
	end
end

function Booth.act(self: any, begin: ((ClientTypes.Body) -> (() -> ())?)?)
	if self.EndAct then
		self.EndAct()
		self.EndAct = nil
	end
	local figure = self.Figures[self.Chosen]
	if begin and figure then
		self.EndAct = begin(figure.Body)
	end
end

function Booth.dress(self: any, character: string, colors: string)
	local old = self.Figures[character]
	self.Colors[character] = colors
	if old then
		self:act(nil)
		self.Figures[character] = nil
		self.Shown = nil
		old.Model:Destroy()
		if old.Second then
			old.Second.Model:Destroy()
		end
		self:_put(character)
	end
end

function Booth.preview(self: any, moveId: string)
	local figure = self.Figures[self.Chosen]
	self:act(nil)
	if figure then
		local character = Characters.get(self.Chosen)
		local second = character.Beside and (character.Styles :: any)[character.Beside]
		-- Whoever of the two can do it shows it.
		local hers = second and table.find(second.Slots, moveId) and not table.find(character.Slots, moveId)
		MovePlayer.preview(if hers then figure.Second.Model else figure.Model, self.Chosen, moveId)
	end
end

-- Where in the picture the figure should be, from -1 to 1 each way, and how many studs away.
function Booth.aim(self: any, x: number, y: number, distance: number, beside: number?)
	self.Aim = { X = x, Y = y, Distance = distance, Beside = beside or 0 }
end

function Booth._step(self: any, dt: number)
	for id, figure in self.Figures do
		local goal = if id == self.Chosen then 1 else 0
		local now = self.Forward[id]
		if math.abs(goal - now) > 0.001 then
			now += (goal - now) * math.min(1, dt * 9)
			self.Forward[id] = now
			self:_stand(figure)
		end
	end
	if not self.HasCamera then
		if Camera.isTaken() then
			return
		end
		Camera.take(OWNER)
		self.HasCamera = true
	end
	local camera = workspace.CurrentCamera
	local size = camera.ViewportSize
	local aim = self.Aim
	local half = math.tan(math.rad(Look.Booth.Fov / 2)) * aim.Distance
	-- Seen a little from above. It is turned down, not moved down, to put the figure higher in the picture: from below, the
	-- edge of the shelf would hide the feet.
	local above = aim.Distance * Look.Booth.Above
	-- Two of them: the middle between both is what should be there.
	local chosen = self.Figures[self.Chosen]
	local beside = aim.Beside - (if chosen and chosen.Second then SECOND_AWAY / 2 else 0)
	local down = math.atan(Look.Booth.Above) + math.atan(aim.Y * half / aim.Distance)
	local goal = ORIGIN
		* CFrame.new(
			self.Places[self.Chosen] + beside - aim.X * half * size.X / math.max(size.Y, 1),
			FEET + 0.3 + above,
			Look.Booth.Forward + aim.Distance
		)
		* CFrame.Angles(-down, 0, 0)
	self.Eye = if self.Eye then self.Eye:Lerp(goal, math.min(1, dt * 8)) else goal
	camera.FieldOfView = Look.Booth.Fov
	camera.CFrame = self.Eye
	self.Lamp.CFrame = ORIGIN * CFrame.new(self.Places[self.Chosen], 14, 5) * self.Lamp.CFrame.Rotation
end

function Booth.close(self: any)
	if self.Closed then
		return
	end
	self.Closed = true
	self:act(nil)
	if self.HasCamera then
		Camera.give(OWNER, BLEND_SECONDS)
	end
	Light.pop(OWNER)
	Sounds.music("Select", nil, nil)
	self.Maid:Clean()
end

return Booth
