--!strict
-- Darkness: the edge of the screen goes dark, as if somebody had put a hand over the lens. For everybody near him.

local Players = game:GetService("Players")

local Look = require("./Look")
local Timeline = require("../../Fx/Timeline")

local EDGE = 0.34 -- share of the screen, from every side
local SIDES = {
	{ Size = UDim2.fromScale(EDGE, 1), At = UDim2.fromScale(0, 0), Turn = 0 },
	{ Size = UDim2.fromScale(EDGE, 1), At = UDim2.fromScale(1 - EDGE, 0), Turn = 180 },
	{ Size = UDim2.fromScale(1, EDGE), At = UDim2.fromScale(0, 0), Turn = 90 },
	{ Size = UDim2.fromScale(1, EDGE), At = UDim2.fromScale(0, 1 - EDGE), Turn = 270 },
}

local Darkness = {}

local frames: { Frame }?
local power = 0
local stop: (() -> ())?

local function make(): { Frame }
	local gui = Instance.new("ScreenGui")
	gui.Name = "HandOverTheLens"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 4 -- under everything one has to read
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local made = {}
	for i, side in SIDES do
		local frame = Instance.new("Frame")
		frame.Size, frame.Position = side.Size, side.At
		frame.BackgroundColor3 = Look.Ink
		frame.BorderSizePixel = 0
		frame.Visible = false
		local fade = Instance.new("UIGradient")
		fade.Rotation = side.Turn
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.45, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = frame
		frame.Parent = gui
		made[i] = frame
	end
	return made
end

-- share: 0 as always, 1 black at the edges.
function Darkness.to(share: number, seconds: number)
	if share == 0 and power == 0 then
		return
	end
	local all: { Frame } = frames or make()
	frames = all
	if stop then
		stop()
	end
	local from = power
	stop = Timeline.add(seconds, function(t)
		power = from + (share - from) * Look.smooth(t)
		for _, frame in ipairs(all) do
			frame.Visible = power > 0.01
			frame.BackgroundTransparency = 1 - power
		end
	end)
end

return Darkness
