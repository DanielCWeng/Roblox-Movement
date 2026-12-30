--!strict
--[[
	Badges: our move annotations, a square tile over the head of whoever earned it. Owner: CORE_KIT.
	Good ones stand on their point, neutral ones lie flat, bad ones are cracked: nobody has to see the colour.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")
local Timeline = require("./Timeline")

local SHOW = Config.Art.BadgeShow
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local SIZE = 2.6 -- studs of the billboard

type Shown = { Body: number, Stop: () -> () }

local Badges = {}

local shown: { Shown } = {}

local function box(parent: Instance, size: UDim2, color: Color3, rotation: number): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = size
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Rotation = rotation
	frame.Parent = parent
	return frame
end

local function tile(badge: any, parent: Instance): { GuiObject }
	local color = Build.rgb((Config.Art.Colors :: any)[badge.Color])
	local bright = color.R * 0.3 + color.G * 0.6 + color.B * 0.1 > 0.55
	local turn = if badge.Tile == "Point" then 45 elseif badge.Tile == "Cracked" then -9 else 0
	local side = if badge.Tile == "Point" then 0.56 else 0.64
	local pieces: { GuiObject } = {
		box(parent, UDim2.fromScale(side + 0.12, side + 0.12), EBONY, turn),
		box(parent, UDim2.fromScale(side, side), color, turn),
	}
	if badge.Tile == "Cracked" then
		-- A piece has broken off and sits a little beside its place.
		local gap = box(parent, UDim2.fromScale(0.05, 0.86), EBONY, 24)
		gap.Position = UDim2.fromScale(0.64, 0.5)
		local corner = box(parent, UDim2.fromScale(0.16, 0.16), color, 30)
		corner.Position = UDim2.fromScale(0.9, 0.2)
		table.insert(pieces, gap)
		table.insert(pieces, corner)
	end
	local sign = Instance.new("TextLabel")
	sign.AnchorPoint = Vector2.new(0.5, 0.5)
	sign.Position = UDim2.fromScale(0.5, 0.5)
	sign.Size = UDim2.fromScale(0.62, 0.56)
	sign.BackgroundTransparency = 1
	sign.Text = badge.Sign
	sign.TextScaled = true
	sign.TextColor3 = if bright then EBONY else IVORY
	sign.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	sign.ZIndex = 3
	sign.Parent = parent
	table.insert(pieces, sign)
	return pieces
end

function Badges.show(body: ClientTypes.Body, id: string)
	local badge = (Config.Art.Badges :: any)[id]
	local wanted = Settings.get("Badges")
	local head = body.Model:FindFirstChild("Head") :: BasePart?
	if not badge or not head or wanted == "Off" or (wanted == "Mine" and not body.IsLocal) then
		return
	end
	for i = #shown, 1, -1 do
		if shown[i].Body == body.Id or #shown >= SHOW.MaxOnScreen then
			shown[i].Stop()
		end
	end

	local board = Instance.new("BillboardGui")
	board.Name = "Badge"
	board.Size = UDim2.fromScale(SIZE, SIZE)
	board.StudsOffsetWorldSpace = Vector3.new(0, SHOW.HeightAboveHead, 0)
	board.LightInfluence = 0
	board.AlwaysOnTop = true
	board.MaxDistance = 140
	board.Adornee = head
	local group = Instance.new("Frame")
	group.BackgroundTransparency = 1
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromScale(1, 1)
	group.Parent = board
	local pieces = tile(badge, group)
	board.Parent = head

	local total = SHOW.PopSeconds + SHOW.HoldSeconds + SHOW.FadeSeconds
	local entry: Shown
	local stop = Timeline.add(total, function(t)
		local now = t * total
		local pop = math.clamp(now / SHOW.PopSeconds, 0, 1)
		-- stamped on: comes from too big, sinks a little too far, sits
		local size = if pop < 1 then 1.9 - 0.98 * pop else 1 - 0.08 * math.max(0, 1 - (now - SHOW.PopSeconds) / 0.08)
		group.Size = UDim2.fromScale(size, size)
		local fade = math.clamp((now - SHOW.PopSeconds - SHOW.HoldSeconds) / SHOW.FadeSeconds, 0, 1)
		for _, piece in pieces do
			if piece:IsA("TextLabel") then
				piece.TextTransparency = fade
			else
				piece.BackgroundTransparency = fade
			end
		end
		group.Position = UDim2.fromScale(0.5, 0.5 - 0.15 * fade)
	end, function()
		board:Destroy()
		local index = table.find(shown, entry)
		if index then
			table.remove(shown, index)
		end
	end)
	entry = { Body = body.Id, Stop = stop }
	table.insert(shown, entry)
end

return Badges
