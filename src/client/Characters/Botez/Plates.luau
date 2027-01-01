--!strict
--[[
	Plates: awakened, each of the two has a small life of her own, and everybody has to be able to read it: a bar over each of
	them in her colour, and over the one who is down a ring of the seconds until she is up again. The eight lamps of the turns
	stand over the one who is steered.
]]

local Build = require("../../Model/Build")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("./Look")

export type Plate = {
	Gui: BillboardGui,
	Show: (on: boolean) -> (),
	-- life: 0 to 1. left: seconds until she is up again. lit: lamps, nil without them
	Set: (life: number, left: number?, lit: number?) -> (),
}

local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local SEEN_FROM = 120 -- studs
local OVER = 3.5 -- studs over the middle of her head
local LAMPS = 8

local Plates = {}

local function frame(parent: Instance, size: UDim2, at: UDim2, color: Color3): Frame
	local made = Instance.new("Frame")
	made.Size, made.Position, made.BackgroundColor3, made.BorderSizePixel = size, at, color, 0
	made.Parent = parent
	return made
end

local function label(parent: Instance, size: UDim2, at: UDim2, words: string): TextLabel
	local made = Instance.new("TextLabel")
	made.BackgroundTransparency = 1
	made.Size, made.Position, made.Text = size, at, words
	made.TextScaled, made.TextColor3 = true, IVORY
	made.TextStrokeColor3, made.TextStrokeTransparency = EBONY, 0
	made.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	made.Parent = parent
	return made
end

function Plates.over(head: BasePart, style: string): Plate
	local color = Look.Of[style]
	local gui = Instance.new("BillboardGui")
	gui.Name = "SisterPlate"
	gui.Adornee = head
	gui.StudsOffsetWorldSpace = Vector3.new(0, OVER, 0)
	gui.Size = UDim2.fromScale(4.6, 1.9)
	gui.LightInfluence = 0
	gui.MaxDistance = SEEN_FROM
	gui.AlwaysOnTop = true
	gui.Enabled = false

	local name = label(
		gui,
		UDim2.fromScale(1, 0.3),
		UDim2.fromScale(0, 0.36),
		if style == "Elder" then "BIG SISTER" else "LITTLE SISTER"
	)
	local back = frame(gui, UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.68), EBONY)
	local full = frame(back, UDim2.fromScale(0.97, 0.6), UDim2.fromScale(0.015, 0.2), color)
	local count = label(gui, UDim2.fromScale(1, 0.66), UDim2.fromScale(0, 0), "")
	local lamps: { Frame } = {}
	for i = 1, LAMPS do
		lamps[i] = frame(gui, UDim2.fromScale(0.09, 0.2), UDim2.fromScale(0.04 + (i - 1) * 0.118, 0.08), EBONY)
	end
	gui.Parent = head.Parent
	return {
		Gui = gui,
		Show = function(on)
			gui.Enabled = on
		end,
		Set = function(life, left, lit)
			local isDown = left ~= nil
			name.Visible = not isDown
			count.Visible = isDown
			count.Text = if left then tostring(math.max(1, math.ceil(left))) else ""
			-- Down, the bar fills up again: when it is full she is there.
			full.Size = UDim2.fromScale(0.97 * math.clamp(life, 0, 1), 0.6)
			full.BackgroundColor3 = if isDown then IVORY else color
			for i, lamp in lamps do
				lamp.Visible = lit ~= nil and not isDown
				lamp.BackgroundColor3 = if i <= (lit or 0) then (if i % 2 == 1 then Look.Pink else Look.Teal) else EBONY
			end
		end,
	}
end

return Plates
