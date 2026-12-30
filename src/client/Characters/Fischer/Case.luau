--!strict
--[[
	Case: what one sees of the briefcase and of what he carries: opened for a moment, or put away altogether.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Paper = require("../../Fx/Paper")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Weapons = require("./Weapons")

type Body = ClientTypes.Body
type Maid = ClientTypes.Maid

local HELD = { "RightBishop", "RightRook", "LeftBishop", "LeftRook" }
local LID = Vector3.new(1.74, 1.22, 0.1)
local FACE = CFrame.new(0, -1.41, -0.24) -- the lower edge of the front, seen from the grip: where the lid hinges
local LINING = Color3.fromRGB(64, 44, 40)
local WIDE_OPEN = math.rad(108)

local random = Random.new()

local Case = {}

-- One that stands somewhere by itself. The pivot is its handle.
function Case.model(): Model
	local model = Pieces.prop("Briefcase", 2, { Color = Look.Leather, Trim = Color3.fromRGB(196, 150, 70) })
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	return model
end

local function hide(item: Instance?, maid: Maid)
	if not item then
		return
	end
	local parts = {}
	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") and part.LocalTransparencyModifier < 1 then
			part.LocalTransparencyModifier = 1
			table.insert(parts, part)
		end
	end
	maid:Add(function()
		for _, part in parts do
			part.LocalTransparencyModifier = 0
		end
	end)
end

-- His hands are empty until the maid is cleaned. keepCase: only the pieces are away.
function Case.empty(body: Body, maid: Maid, keepCase: boolean?)
	for _, name in HELD do
		hide(body.Costume[name], maid)
	end
	if not keepCase then
		hide(body.Costume.Case, maid)
	end
end

function Case.isOut(body: Body): boolean
	return (body.Costume :: any).Case ~= nil and not body.Model:GetAttribute("Awake")
end

-- The lid falls open and shuts again. from, to: frames of the body's own time; `inside`: the other piece can be seen in it.
function Case.open(body: Body, from: number, to: number, inside: string?): () -> ()
	local case = body.Costume.Case :: any
	if not case or not Case.isOut(body) then
		return function() end
	end
	local lid = Build.part("Block", LID, Pool.Away, Look.Leather, { Anchored = true })
	local back = Build.part("Block", LID, Pool.Away, LINING, { Anchored = true })
	local folder = workspace:FindFirstChild("Effects")
	lid.Parent, back.Parent = folder, folder
	local piece = if inside == "Rook" then Weapons.rook() elseif inside == "Bishop" then Weapons.bishop() else nil
	if piece then
		piece:ScaleTo(if inside == "Rook" then 0.62 else 0.4)
		for _, part in piece:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
			end
		end
		piece.Parent = folder
	end
	return Hands.draw(body, to, function(frame)
		local open = math.clamp((frame - from) / 3, 0, 1) * math.clamp((to - frame) / 2.5, 0, 1)
		local front = case:GetPivot() * FACE
		local isOpen = open > 0
		lid.CFrame = if isOpen
			then front * CFrame.Angles(-WIDE_OPEN * open, 0, 0) * CFrame.new(0, LID.Y / 2, 0)
			else Pool.Away
		back.CFrame = if isOpen then front * CFrame.new(0, LID.Y / 2, 0.02) else Pool.Away
		if piece then
			piece:PivotTo(
				if isOpen
					then front * CFrame.new(-0.62, LID.Y / 2, -0.08) * CFrame.Angles(0, 0, math.pi / 2)
					else Pool.Away
			)
		end
	end, function()
		lid:Destroy()
		back:Destroy()
		if piece then
			piece:Destroy()
		end
	end)
end

-- Sheets from the case: his notes.
function Case.sheets(at: Vector3, count: number, speed: number)
	for _ = 1, count do
		local way = random:NextUnitVector()
		Paper.throw({
			At = at + way * 0.4,
			Velocity = Vector3.new(way.X, math.abs(way.Y) * 0.8 + 0.3, way.Z) * speed * random:NextNumber(0.6, 1.1),
			Size = Vector3.new(0.86, 0.03, 1.2),
			Color = Look.Paper,
			Flutter = 1,
			Rest = 0.8,
		})
	end
end

return Case
