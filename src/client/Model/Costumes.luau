--!strict
--[[
	Costumes: dresses bodies on this client, from the character's Costume module.
	Without a module a body keeps its plain wooden look and gets a face. Far away only the largest parts stay.
]]

local Players = game:GetService("Players")

local Build = require("./Build")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Data = require("@game/ReplicatedStorage/Shared/Characters")
local Face = require("./Face")
local Outfits = require("./Outfits")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body
type Maid = ClientTypes.Maid

local LIMITS = Config.Art.Limits
local EBONY = Build.rgb(Config.Art.Colors.Ebony)

local Costumes = {}

-- Costume parts of each body from the largest to the smallest, and whether it shows all of them now.
type Dressed = { Parts: { BasePart }, Near: boolean, Again: () -> () } -- Again: everything off and on again
local dressed: { [Body]: Dressed } = {}

-- The pieces of each mannequin, which has no body of its own until somebody asks for one.
local ofMannequin: { [Model]: { [string]: Instance } } = {}

-- The player's own colours: the attribute CostumeColors is the id of a good. Otherwise the character's.
local function colorsOf(model: Model, character: string): ClientTypes.CostumeColors
	local plain = Data.get(character).Colors
	local colors = { Build.rgb(plain.Main), Build.rgb(plain.Accent), Build.rgb(plain.Ink) }
	local chosen = model:GetAttribute("CostumeColors")
	if type(chosen) == "string" then
		for _, good in Config.Goods do
			if good.Id == chosen and good.Character == character and good.Colors then
				for i, color in good.Colors do
					colors[i] = Build.rgb(color)
				end
			end
		end
	end
	return { Main = colors[1], Accent = colors[2], Ink = colors[3], Outfit = Outfits.of(model) }
end

local function bare(model: Model): { [Instance]: boolean }
	local before = {}
	for _, item in model:GetDescendants() do
		before[item] = true
	end
	return before
end

local function put(model: Model, character: string, maid: Maid): { [string]: Instance }
	local module: ClientTypes.Costume? = Characters.part(character, "Costume")
	if not module then
		return Face.build(model, { Brow = EBONY })
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Color = Build.rgb(module.Skin :: any)
		end
	end
	local ok, pieces = pcall(module.Dress, model, maid, colorsOf(model, character))
	if not ok then
		warn(`[Costumes] {character}: {pieces}`)
		return {}
	end
	-- Copies of the body find a piece again by its name (Bodies.double), so nothing may be called like something else.
	for name, piece in pieces do
		piece.Name = name
	end
	return pieces
end

local function undress(body: Body)
	local old = body.Costume.Maid :: any
	if old then
		old:Clean()
	end
	body.Costume = {}
end

function Costumes.dress(body: Body)
	local model = body.Model
	local before = bare(model)
	local maid: any = Trove.new()
	body.Maid:Add(maid)
	-- Costumes make limbs slimmer. Whoever dresses again starts from the body everybody has.
	for item in before do
		if item:IsA("BasePart") then
			local size = item.Size
			maid:Add(function()
				item.Size = size
			end)
		end
	end
	local pieces = put(model, body.Character.Id, maid)
	table.clear(body.Costume)
	for name, piece in pieces do
		body.Costume[name] = piece
	end
	local parts: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if not before[item] then
			maid:Add(item)
			if item:IsA("BasePart") and item.Name ~= "Root" then
				table.insert(parts, item)
			end
		end
	end
	table.sort(parts, function(a, b)
		return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
	end)
	local function again()
		maid:Clean()
		undress(body)
		Costumes.dress(body)
	end
	dressed[body] = { Parts = parts, Near = true, Again = again }
	body.Maid:Add(function()
		dressed[body] = nil
	end)
	maid:Add(function()
		if dressed[body] and dressed[body].Parts == parts then
			dressed[body] = nil
		end
	end)

	local module: ClientTypes.Costume? = Characters.part(body.Character.Id, "Costume")
	local function awake()
		if not module then
			return
		elseif model:GetAttribute("Awake") then
			if module.Awaken then
				module.Awaken(body)
			end
		elseif module.Calm then
			module.Calm(body)
		end
	end
	maid:Connect(model:GetAttributeChangedSignal("Awake"), awake)
	maid:Connect(model:GetAttributeChangedSignal("CostumeColors"), again)
	if model:GetAttribute("Awake") then
		awake()
	end
end

-- Everybody who plays this character changes: there is something new to wear.
function Costumes.change(character: string)
	for body, state in table.clone(dressed) do
		if body.Character.Id == character then
			state.Again()
		end
	end
end

-- Far away costumes lose their small parts. Called a few times a second by CostumesSystem.
function Costumes.simplify(eye: Vector3)
	for body, state in dressed do
		local near = (body.Root.Position - eye).Magnitude <= LIMITS.CostumeWithin
		if near ~= state.Near then
			state.Near = near
			for i, part in state.Parts do
				part.LocalTransparencyModifier = if near or i <= LIMITS.CostumeFarParts then 0 else 1
			end
		end
	end
end

-- A standard body with a costume and no fighter behind it: character select, scenes, shop. Stands anchored at the origin.
-- colors: id of bought colours in Config.Goods.
function Costumes.mannequin(character: string, colors: string?): Model
	local plain = Instance.new("HumanoidDescription")
	local model = Players:CreateHumanoidModelFromDescription(plain, Enum.HumanoidRigType.R15)
	model.Name = character
	model:SetAttribute("Character", character)
	model:SetAttribute("CostumeColors", colors)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root.Anchored = true
	humanoid.EvaluateStateMachine = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	local maid: any = Trove.new()
	ofMannequin[model] = put(model, character, maid)
	model.Destroying:Connect(function()
		ofMannequin[model] = nil
		maid:Clean()
	end)
	return model
end

function Costumes.piecesOf(mannequin: Model): { [string]: Instance }
	return ofMannequin[mannequin] or {}
end

return Costumes
