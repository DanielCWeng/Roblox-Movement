--!strict
--[[
	KnockoutStamp: you have knocked somebody out. The word is slammed onto the picture, the camera jumps, and for a moment
	there is nothing else. After a finisher it waits until the scene is over. Duels have their own ending.
]]

local Avenge = require("./Shared/Avenge")
local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Shape = require("./Kit/Shape")
local Sounds = require("../Sound/Sounds")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Stamp = { Name: string, Even: boolean, At: number }

local FEEL = Config.Feel.KnockoutMoment
local SECONDS, FADE = 1.5, 0.2
local STALE_SECONDS = 15 -- longer than any finisher: whatever kept it back, the moment has passed
local SLAM_FROM, SLAM_SECONDS = 2.4, 0.13
local BRASS = Build.rgb(Config.Art.Colors.Brass)

local KnockoutStamp = {
	Order = Look.Layers.Strips,
	Until = 0, -- os.clock: Screens/Announce keeps its big words back until then
}

local waiting: Stamp? = nil

function KnockoutStamp.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.Card and not now.InScene and now.Page == nil
end

function KnockoutStamp.start()
	Events.KnockoutSeen:Connect(function(knockout)
		local own = Bodies.mine()
		local victim = Bodies.get(knockout.Victim)
		if own and victim == own then
			waiting = nil
		end
		if not own or not victim or victim == own or knockout.By ~= own.Id or Now.State.InDuel then
			return
		end
		local isEven = Avenge.settles(victim)
		if isEven then
			Avenge.over()
		end
		waiting = { Name = People.body(victim), Even = isEven, At = os.clock() }
	end)
	Avenge.start()
end

function KnockoutStamp.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local size = if shape.Compact then 72 else 120
	local frame = Make("CanvasGroup", {
		Name = "Stamp",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if shape.Compact then 0.34 else 0.3),
		Size = UDim2.fromOffset(size * 5, size * 2),
		Rotation = -5,
		Visible = false,
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = frame })
	local big = Write.over(frame, Words.KnockoutStamp, {
		Name = "Big",
		Font = "Display",
		TextSize = size,
		TextColor3 = "Brass",
		Size = UDim2.new(1, 0, 0, size * 1.15),
	})
	local name = Write.over(frame, "", {
		Name = "Who",
		TextSize = if shape.Compact then Look.Body else Look.Big,
		Position = UDim2.fromOffset(0, size * 1.15),
	})
	local since = -math.huge
	return function()
		local new = waiting
		waiting = nil
		if new and os.clock() - new.At < STALE_SECONDS then
			since = os.clock()
			KnockoutStamp.Until = since + SECONDS + FADE
			big.Text = if new.Even then Words.EvenStamp else Words.KnockoutStamp
			name.Text = new.Name
			frame.Visible = true
			Motion.pop(scale, SLAM_FROM, SLAM_SECONDS)
			Camera.kick(FEEL.Fov, FEEL.FovSeconds)
			Camera.shake(FEEL.Shake)
			Fx.flash(BRASS, FEEL.Flash, FEEL.FlashSeconds)
			Sounds.play("Triumph")
		end
		if frame.Visible then
			local age = os.clock() - since
			frame.GroupTransparency = math.clamp((age - SECONDS) / FADE, 0, 1)
			frame.Visible = age < SECONDS + FADE
		end
	end
end

return KnockoutStamp
