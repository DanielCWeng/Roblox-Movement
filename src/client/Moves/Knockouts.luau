--!strict
--[[
	Knockouts: whoever is knocked out turns into a wooden chess piece of their character's kind, tips over and falls apart
	into squares. Owner: CORE_KIT. Whoever did it may have bought another ending; client/Modes puts those into Endings.
]]

local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../Scenes/Doubles")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local Paper = require("../Fx/Paper")
local Pieces = require("../Model/Pieces")
local Sounds = require("../Sound/Sounds")
local Timeline = require("../Fx/Timeline")

type Body = ClientTypes.Body

local HEIGHT = 5
local STAND, TIP, LIE = 0.16, 0.42, 0.55 -- seconds
local MAPLE = Build.rgb(Config.Art.Colors.Maple)

-- What an ending gets. The piece is its own from then on: it has to destroy it.
export type Plan = {
	Piece: Model, -- stands on Foot
	Foot: CFrame, -- on the floor, looking the way it falls
	Height: number,
	Color: Color3, -- of whoever was knocked out
	By: Body,
}

local Knockouts = {
	Endings = {} :: { [string]: (Plan) -> () }, -- by the attribute KnockoutEffect of the winner
	MayShow = nil :: ((Body) -> boolean)?, -- somebody may not want to see them
}

-- Hides a body on this client only; whoever comes back is a new model.
local function hide(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = 1
			item.Transparency = 1
		elseif item:IsA("Decal") then
			item.Transparency = 1
		elseif item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam") then
			(item :: any).Enabled = false
		end
	end
end

-- How far over it is at t, 0 to 1: falls faster and faster, bounces once.
local function tipped(t: number): number
	if t < 0.72 then
		return (t / 0.72) ^ 2.4
	end
	local bounce = (t - 0.72) / 0.28
	return 1 - 0.09 * math.sin(bounce * math.pi)
end

local function fallApart(at: CFrame, color: Color3)
	for i = 1, 26 do
		local along = (i - 0.5) / 26 * HEIGHT
		local side = Vector3.new(math.sin(i * 2.4), 0.4 + (i % 3) * 0.35, math.cos(i * 2.4))
		Paper.throw({
			At = (at * CFrame.new(0, along, 0)).Position + side * 0.4,
			Velocity = side * (7 + i % 5),
			Size = Vector3.new(0.35 + (i % 4) * 0.12, 0.12, 0.35 + (i % 3) * 0.14),
			Color = if i % 4 == 0 then color else MAPLE:Lerp(Color3.new(0, 0, 0), (i % 5) * 0.06),
			Material = Enum.Material.Wood,
			Flutter = 0.25,
			Rest = 0.8,
		})
	end
end

-- The usual one.
function Knockouts.topple(plan: Plan)
	local piece, foot, color = plan.Piece, plan.Foot, plan.Color
	local away = foot.LookVector
	local radius = HEIGHT * 0.24
	local lying = foot
	Timeline.add(STAND + TIP + LIE, function(t)
		local now = t * (STAND + TIP + LIE)
		local over = tipped(math.clamp((now - STAND) / TIP, 0, 1))
		-- It turns over the edge of its foot, like a real one.
		local wobble = if now < STAND then math.sin(now / STAND * math.pi * 2) * 0.05 else 0
		lying = foot
			* CFrame.new(0, 0, -radius)
			* CFrame.Angles(-over * math.pi / 2 * 0.97 + wobble, 0, 0)
			* CFrame.new(0, 0, radius)
		piece:PivotTo(lying)
	end, function()
		piece:Destroy()
		fallApart(lying, color)
		Fx.dust(foot.Position + away * HEIGHT / 2, 4)
	end)
	task.delay(STAND + TIP * 0.72, function()
		Sounds.play("WoodFall", foot.Position + away * HEIGHT / 2)
		Fx.dust(foot.Position + away * HEIGHT * 0.6, 3.5)
	end)
end

function Knockouts.show(body: Body, by: Body?)
	local costume = Characters.part(body.Character.Id, "Costume")
	local color = Build.rgb(body.Character.Colors.Main)
	local place = body.Root.CFrame
	local height = Paper.floor(place.Position, 40) or place.Y - 3
	local away = if by then place.Position - by.Root.Position else place.LookVector
	away = Vector3.new(away.X, 0, away.Z)
	away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
	local foot = CFrame.lookAlong(Vector3.new(place.X, height, place.Z), away)

	hide(body.Model)
	local piece = Pieces.piece((costume and costume.Piece) or "Pawn", HEIGHT, { Color = MAPLE, Trim = color })
	piece.Parent = workspace:FindFirstChild("Effects")
	piece:PivotTo(foot)
	Fx.squares(CFrame.lookAlong(place.Position, Vector3.yAxis), 8, 10, color)
	Fx.badge(body, "Mate")
	Sounds.play("KnockOut", foot.Position)

	local id = if by then by.Model:GetAttribute("KnockoutEffect") else nil
	local ending = if type(id) == "string" then Knockouts.Endings[id] else nil
	local plan = { Piece = piece, Foot = foot, Height = HEIGHT, Color = color, By = by :: Body }
	if by and ending and (not Knockouts.MayShow or Knockouts.MayShow(by)) then
		ending(plan)
	else
		Knockouts.topple(plan)
	end
end

function Knockouts.seen(message: any)
	local victim = Bodies.get(message.Victim)
	local by = if message.By then Bodies.get(message.By) else nil
	if victim then
		task.spawn(function()
			-- Knocked out in a scene that is on this screen: it tips over once everybody is back on the map.
			while Doubles.isCovered(victim) and victim.Model.Parent do
				task.wait()
			end
			if victim.Model.Parent then
				Knockouts.show(victim, by)
			end
		end)
	end
	local own = Bodies.mine()
	Events.KnockoutSeen:Fire({
		Victim = message.Victim,
		By = message.By,
		Assists = message.Assists,
		MoveId = message.Move,
		Mine = own ~= nil
			and (message.By == own.Id or message.Victim == own.Id or table.find(message.Assists, own.Id) ~= nil),
	})
end

return Knockouts
