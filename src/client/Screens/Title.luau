--!strict
--[[
	Title: the very first visit, once. The camera flies over the table down to where you stand, the logo comes up, and any
	button starts. Skipping is allowed from the first moment.
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Bodies = require("../Bodies")
local Camera = require("../View/Camera")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Logo = require("./Shared/Logo")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Slip = require("./Kit/Slip")
local Sounds = require("../Sound/Sounds")
local Words = require("./Words")
local Write = require("./Kit/Write")

local CAMERA = "Title"
local FLIGHT_SECONDS = 2.5
local FROM = { Height = 105, Back = 150, Aside = 60 } -- studs from your body, against the way it looks
local LAND_SECONDS = 0.5

-- Which presses mean "go on": anything a finger can do except moving the mouse or a stick.
local PRESSES = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
	[Enum.UserInputType.Gamepad1] = true,
}

local Title = { Order = Look.Layers.Cards, Holds = true }

local flight: { At: number, From: CFrame }? = nil

function Title.Shows(now: Now.Now): boolean
	return now.Phase == "Title"
end

local function fly()
	local body = Bodies.mine()
	if not body then
		return
	end
	local own = flight
	if not own then
		if Camera.isTaken() then
			return
		end
		Camera.take(CAMERA)
		local stand = body.Root.CFrame
		local eye = stand.Position
			- stand.LookVector * FROM.Back
			+ stand.RightVector * FROM.Aside
			+ Vector3.yAxis * FROM.Height
		own = { At = os.clock(), From = CFrame.lookAt(eye, stand.Position + stand.LookVector * 40) }
		flight = own
	end
	if own then
		local t = if Motion.isReduced() then 1 else math.min((os.clock() - own.At) / FLIGHT_SECONDS, 1)
		local eased = 1 - (1 - t) ^ 3
		workspace.CurrentCamera.CFrame = own.From:Lerp(Camera.own(), eased)
	end
end

function Title.start()
	local pressed = false
	RunService.RenderStepped:Connect(function()
		if Now.State.Phase == "Title" then
			fly()
		elseif flight then
			flight = nil
			Camera.give(CAMERA, LAND_SECONDS)
		end
	end)
	UserInputService.InputBegan:Connect(function(input)
		if Now.State.Phase == "Title" and PRESSES[input.UserInputType] and not pressed then
			pressed = true
			Now.TitleSeen = true -- at once; the server only hears of it
			Sounds.play("Choose")
			ClientState.ask("Begin")
		end
	end)
end

function Title.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local width = if shape.Compact and not shape.Portrait then 150 elseif shape.Compact then 220 else 270
	local logo, tick = Logo.new({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if shape.Portrait then 0.24 elseif shape.Compact then 0.27 else 0.25),
		Parent = root,
	}, width)
	Motion.enter(logo, 0, -Look.SlideFrom)
	local slip = Slip({
		Name = "Press",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if shape.Compact then -34 else -80),
		Parent = root,
	}, 40)
	Write.line(slip, if shape.Touch then Words.TapAnywhere else Words.PressAnything, {
		TextSize = Look.Big,
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	return tick
end

return Title
