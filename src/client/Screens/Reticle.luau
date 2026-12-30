--!strict
--[[
	Reticle: a small open square in the middle, only with the lock on or with a gamepad. It closes when a punch would
	reach. Whoever a gamepad is locked on to wears four brass corners.
]]

local Aim = require("../Control/Aim")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Corners = require("./Kit/Corners")
local Input = require("../Control/Input")
local LockOn = require("../Control/LockOn")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Now = require("./Shared/Now")
local Players = game:GetService("Players")
local Shape = require("./Kit/Shape")
local ShiftLock = require("../Control/ShiftLock")
local Theme = require("./Kit/Theme")

local OPEN, CLOSED = 22, 14
local REACH_DEGREES = 20

local Reticle = { Order = Look.Layers.World, Whole = true }

function Reticle.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and now.HasBody and not now.InScene and not now.Card and now.Page == nil
end

function Reticle.build(root: Frame, maid: ClientTypes.Maid, _shape: Shape.Shape): (number) -> ()
	local frame = Make("Frame", {
		Name = "Reticle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = OPEN,
		Parent = root,
	})
	local pieces = Corners(frame, { Color = "Ivory", Thickness = 3, Share = 0.34 })
	local board = Make("BillboardGui", {
		Name = "LockedOn",
		Size = UDim2.fromScale(5, 6.4),
		LightInfluence = 0,
		AlwaysOnTop = true,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	maid:Add(board)
	Corners(Make("Frame", { Size = UDim2.fromScale(1, 1), Parent = board }), {
		Color = "Brass",
		Thickness = 4,
		Share = 0.2,
	})
	local reach = Config.Feel.M1.Shape.Size[3] + 1
	local reaches: boolean? = nil
	return function()
		local isOn = ShiftLock.isOn() or Input.device() == "Gamepad"
		frame.Visible = isOn
		local target = LockOn.target()
		board.Enabled = target ~= nil
		if target then
			board.Adornee = target.Root
		end
		if not isOn then
			return
		end
		local now = Aim.sighted(reach, REACH_DEGREES) ~= nil
		if now ~= reaches then
			reaches = now
			local size = if now then CLOSED else OPEN
			frame.Size = UDim2.fromOffset(size, size)
			for _, piece in pieces do
				piece.BackgroundColor3 = Theme.color(if now then "Brass" else "Ivory")
			end
		end
	end
end

return Reticle
