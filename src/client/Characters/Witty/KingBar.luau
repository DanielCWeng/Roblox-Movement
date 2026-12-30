--!strict
-- KingBar: health of the Big King, worn under his moustache: up over his cross nobody near him would see it.
-- Grey when he shrugs a blow off: try something else.

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Paint = require("./Paint")
local Timeline = require("../../Fx/Timeline")

local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local STONE = Color3.fromRGB(150, 152, 168)
local SEEN_FROM = 140 -- studs

export type Bar = { Gui: BillboardGui, Place: (at: Vector3) -> (), Set: (share: number, dull: boolean) -> () }

local KingBar = {}

function KingBar.on(king: Model, owner: ClientTypes.Body): Bar
	local chest = Build.part("Block", Vector3.one * 0.2, CFrame.identity, EBONY, { Anchored = true, Transparency = 1 })
	chest.Parent = king
	local gui = Instance.new("BillboardGui")
	gui.Name = "KingBar"
	gui.Adornee = chest
	gui.LightInfluence = 0
	gui.MaxDistance = SEEN_FROM
	gui.AlwaysOnTop = true
	gui.Size = UDim2.fromScale(7, 1.4)
	local function frame(size: UDim2, at: UDim2, color: Color3, parent: Instance): Frame
		local made = Instance.new("Frame")
		made.AnchorPoint = Vector2.new(0, 0.5)
		made.Size, made.Position, made.BackgroundColor3, made.BorderSizePixel = size, at, color, 0
		made.Parent = parent
		return made
	end
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.5)
	label.Text = Names.text((owner.Character.Awakening :: any).Name)
	label.TextScaled, label.TextColor3 = true, IVORY
	label.TextStrokeColor3, label.TextStrokeTransparency = EBONY, 0
	label.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	label.Parent = gui
	local back = frame(UDim2.fromScale(1, 0.4), UDim2.fromScale(0, 0.76), EBONY, gui)
	local lost = frame(UDim2.fromScale(0.97, 0.66), UDim2.fromScale(0.015, 0.5), IVORY, back)
	local full = frame(UDim2.fromScale(0.97, 0.66), UDim2.fromScale(0.015, 0.5), Paint.Leaf, back)
	gui.Parent = king
	local shown = 1
	return {
		Gui = gui,
		Place = function(at)
			chest.Position = at
		end,
		Set = function(share, dull)
			local before = shown
			shown = share
			full.Size = UDim2.fromScale(0.97 * share, 0.66)
			Timeline.add(0.45, function(t)
				full.BackgroundColor3 = (if dull then STONE else IVORY):Lerp(Paint.Leaf, math.min(1, t * 2))
				lost.Size = UDim2.fromScale(0.97 * (before + (share - before) * Paint.smooth(t * 1.6 - 0.6)), 0.66)
			end)
		end,
	}
end

return KingBar
