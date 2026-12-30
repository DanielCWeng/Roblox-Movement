--!strict
--[[
	Carried: a pawn over somebody's head, on its way to be thrown. Owner: MAP. The server takes the bollard away and says
	who has it (server/World/Throwables); once thrown it is an ordinary shot, drawn by Moves/Flights.
]]

local CollectionService = game:GetService("CollectionService")

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Clip = require("../Anim/Clip")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paint = require("@game/ReplicatedStorage/Shared/MapKit/Paint")
local Pieces = require("../Model/Pieces")
local Sounds = require("../Sound/Sounds")

type Body = ClientTypes.Body

local HEIGHT = Config.Place.Throwables.Height * 0.72 -- in the hands it looks larger than on the street
local OVER = CFrame.new(0, 2.35, -0.1) -- its foot, from the middle of the body

-- The hands hold it at its foot, elbows out; the weight rocks a little.
local up = {
	LeftHand = { -0.72, 5.75, -0.1, -1, 0, -0.2 },
	RightHand = { 0.72, 5.75, -0.1, 1, 0, -0.2 },
	Waist = { 5, 0, 0 },
}
local heavy = {
	LeftHand = { -0.72, 5.62, -0.1, -1, 0, -0.2 },
	RightHand = { 0.72, 5.62, -0.1, 1, 0, -0.2 },
	Waist = { 7, 0, 2 },
}
local LIFT = Clip.new(64, { { 0, up }, { 32, heavy, "InOut" }, { 64, up, "InOut" } }, { Looped = true, Face = "Shut" })

local Carried = {}

local held: { [string]: { Body: Body, Piece: Model } } = {}

local function letGo(id: string)
	local one = held[id]
	if one then
		held[id] = nil
		one.Piece:Destroy()
		Animator.stop(one.Body, "Stance", 0.12)
	end
end

-- It is still standing on the street when we hear that it has been taken.
local function colorOf(id: string): Color3
	for _, model in CollectionService:GetTagged("Throwable") do
		if model.Name == id then
			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency < 1 then
					return part.Color
				end
			end
		end
	end
	return Paint.color("Ivory")
end

local function lift(id: string, body: Body)
	letGo(id)
	local piece = Pieces.piece("Pawn", HEIGHT, { Color = colorOf(id) })
	piece.Parent = workspace:FindFirstChild("Effects") or workspace
	held[id] = { Body = body, Piece = piece }
	Animator.playAnim(body, LIFT, "Stance", { Upper = true, FadeSeconds = 0.12 })
	Sounds.play("BoardClack", body.Root, { Pitch = 0.7, Group = "World" })
end

-- Channel World, Kind Throwable: taken by a fighter, thrown or dropped (no fighter), standing there again (At).
function Carried.heard(message: any)
	local body = if message.Fighter then Bodies.get(message.Fighter) else nil
	if body then
		lift(message.Id, body)
	else
		letGo(message.Id)
		if message.At then
			Sounds.play("BoardClack", (message.At :: CFrame).Position, { Volume = 0.5, Group = "World" })
		end
	end
end

function Carried.isBy(body: Body): boolean
	for _, one in held do
		if one.Body == body then
			return true
		end
	end
	return false
end

function Carried.step()
	for id, one in held do
		if one.Body.Model.Parent then
			one.Piece:PivotTo(one.Body.Root.CFrame * OVER)
		else
			letGo(id)
		end
	end
end

return Carried
