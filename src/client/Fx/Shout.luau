--!strict
--[[
	Shout: one word that stands in the air for a moment where something has just happened, printed like a stamp: comes from
	too big, sits, goes up and is gone. For the few hits that everybody quotes; all else has its badge.
]]

local Build = require("../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Timeline = require("./Timeline")

export type Options = {
	Color: Color3?, -- default ivory
	Height: number?, -- of the line, in studs; default 1.6
	Tilt: number?, -- degrees; default a few to either side
	Seconds: number?, -- default 0.75
}

local IVORY, EBONY = Build.rgb(Config.Art.Colors.Ivory), Build.rgb(Config.Art.Colors.Ebony)
local POP, SITS, FADE = 0.1, 0.09, 0.22 -- seconds
local TOO_BIG, TOO_SMALL = 1.9, 0.9 -- sizes on the way
local RISES = 1 -- studs
local SEEN_WITHIN = 120

local random = Random.new()

local Shout = {}

-- A place on the left of the fight, for whoever is looking: over it are the badge and the bar, on the right the numbers.
function Shout.beside(at: Vector3, studs: number, up: number): Vector3
	return at - workspace.CurrentCamera.CFrame.RightVector * studs + Vector3.new(0, up, 0)
end

function Shout.word(at: Vector3, text: string, options: Options?)
	local o: Options = options or {}
	local height = o.Height or 1.6
	local seconds = o.Seconds or 0.75
	local part = Build.part("Block", Vector3.one * 0.1, CFrame.new(at), IVORY, { Anchored = true, Shadow = false })
	part.Transparency = 1
	local board = Instance.new("BillboardGui")
	board.Name = "Shout"
	board.LightInfluence = 0
	board.MaxDistance = SEEN_WITHIN
	-- The label has room around it for the moment in which it is too big.
	local wide = height * math.max(2, #text * 0.62)
	board.Size = UDim2.fromScale(wide * TOO_BIG, height * TOO_BIG)
	board.Adornee = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Rotation = o.Tilt or random:NextNumber(3, 9) * (if random:NextNumber() < 0.5 then -1 else 1)
	label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = o.Color or IVORY
	label.TextStrokeColor3 = EBONY
	label.TextStrokeTransparency = 0
	label.Parent = board
	board.Parent = part
	part.Parent = workspace:FindFirstChild("Effects")
	Timeline.add(seconds, function(t)
		local now = t * seconds
		local size = if now < POP
			then TOO_BIG + (TOO_SMALL - TOO_BIG) * now / POP
			else TOO_SMALL + (1 - TOO_SMALL) * math.min((now - POP) / SITS, 1)
		label.Size = UDim2.fromScale(size / TOO_BIG, size / TOO_BIG)
		part.CFrame = CFrame.new(at + Vector3.new(0, RISES * t * t, 0))
		local fade = math.clamp((now - seconds + FADE) / FADE, 0, 1)
		label.TextTransparency, label.TextStrokeTransparency = fade, fade
	end, function()
		part:Destroy()
	end)
end

return Shout
