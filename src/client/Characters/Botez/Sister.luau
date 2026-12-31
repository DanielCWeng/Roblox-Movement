--!strict
--[[
	Sister: the other one of the two as somebody to look at. The game has one body per player, so the second sister is a figure
	on each screen: the same body in the other clothes. She has poses and a clock like everybody else, so whatever works on a
	fighter works on her. The fight, the emotes, the scenes and the shelf of the character select all put her up with this.
]]

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Costumes = require("../../Model/Costumes")
local Doubles = require("../../Scenes/Doubles")

type Body = ClientTypes.Body
type Maid = ClientTypes.Maid

export type Beat = { Pose: string, At: number?, Speed: number?, From: number?, Fade: number?, Mirror: boolean? }

local ID = "Botez"
local OTHER = { Younger = "Elder", Elder = "Younger" }
local FAST = 120 -- studs per second: quicker than this she has been put somewhere, and nobody walks there

local Sister = {}

function Sister.styleOf(model: Instance): string
	return if model:GetAttribute("Style") == "Elder" then "Elder" else "Younger"
end

function Sister.other(model: Instance): string
	return (OTHER :: any)[Sister.styleOf(model)]
end

-- A sister for this body: the one who isn't the body itself, in the same bought colours.
function Sister.new(of: Model, parent: Instance, maid: Maid, style: string?): Body
	local model = Costumes.mannequin(ID, of:GetAttribute("CostumeColors") :: string?)
	model.Name = "Sister"
	model:SetAttribute("Style", style or Sister.other(of))
	maid:Add(model)
	model.Parent = parent
	local body = Bodies.figure(model, ID, maid)
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			body.Costume[item.Name] = item
		end
	end
	return body
end

-- feet: where she stands. dt: she walked there since the last picture, and her legs show it; nil: she was put there.
function Sister.place(body: Body, feet: CFrame, dt: number?)
	local before = body.Root.Position
	Doubles.place(body, feet)
	local way = if dt and dt > 0 then (body.Root.Position - before) / dt else Vector3.zero
	body.Root.AssemblyLinearVelocity = if way.Magnitude < FAST then way else Vector3.zero
end

-- Up beside somebody else for a while: the shelf, an emote. where(): the feet, asked for in every picture.
function Sister.beside(body: Body, offset: CFrame): CFrame
	return body.Root.CFrame * CFrame.new(0, -Doubles.feet(body), 0) * offset
end

-- In a scene: she does these poses one after the other, like Stage.Pose for the cast.
function Sister.act(body: Body, beats: { Beat }): (t: number, face: string?) -> ()
	local full: { Doubles.Beat } = {}
	for i, beat in beats do
		full[i] = {
			Pose = beat.Pose,
			At = beat.At or 0,
			Speed = beat.Speed or 1,
			From = beat.From or 0,
			Fade = beat.Fade or 0.12,
			Mirror = beat.Mirror == true,
		}
	end
	return function(t, face)
		Doubles.pose(body, full, t, face)
	end
end

return Sister
