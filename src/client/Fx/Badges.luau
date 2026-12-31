--!strict
--[[
	Badges: how good a move was, a round disc over the head of whoever earned it.
	Every kind has a sign of its own, so nobody has to see the colour. Colours and signs: Config.Art.Badges.
]]

local BadgeIcons = require("@game/ReplicatedStorage/Shared/Core/BadgeIcons")
local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Settings = require("../Modes/Settings")
local Timeline = require("./Timeline")

local SHOW = Config.Art.BadgeShow

type Shown = { Body: number, Stop: () -> () }

local Badges = {}

local shown: { Shown } = {}

local function disc(parent: Instance, share: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(share, share)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

local function draw(badge: any, parent: Instance): { GuiObject }
	local color, ink = Build.rgb(badge.Color), Build.rgb(badge.Ink or SHOW.Ink)
	local pieces: { GuiObject } =
		{ disc(parent, 0.9, Build.rgb(SHOW.Edge)), disc(parent, 0.83, Build.rgb(SHOW.Ink)), disc(parent, 0.76, color) }
	if badge.Icon then
		local area = Instance.new("Frame")
		area.AnchorPoint = Vector2.new(0.5, 0.5)
		area.Position = UDim2.fromScale(0.5, 0.5)
		area.Size = UDim2.fromScale(0.46, 0.46)
		area.BackgroundTransparency = 1
		area.Parent = parent
		for _, span in BadgeIcons.spans(badge.Icon, SHOW.IconRows) do
			local strip = Instance.new("Frame")
			strip.BorderSizePixel = 0
			strip.Position = UDim2.fromScale(span.X0, span.Y0)
			strip.Size = UDim2.new(span.X1 - span.X0, 0, span.Y1 - span.Y0, 1) -- 1 px more: no hairlines between strips
			strip.BackgroundColor3 = if span.Kind == "Cut" then color else ink
			strip.ZIndex = if span.Kind == "Cut" then 4 else 3
			strip.Parent = area
			table.insert(pieces, strip)
		end
		return pieces
	end
	local sign = Instance.new("TextLabel")
	sign.AnchorPoint = Vector2.new(0.5, 0.5)
	sign.Position = UDim2.fromScale(0.5, 0.5)
	sign.Size = UDim2.fromScale(0.72, 0.72)
	sign.BackgroundTransparency = 1
	sign.Text = badge.Sign
	sign.TextScaled = true
	sign.TextColor3 = ink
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
	-- One's own head is between the camera and whom one is hitting: there the badge stands aside.
	local size = if body.IsLocal then SHOW.OwnSize else SHOW.Size
	board.Size = UDim2.fromScale(size, size)
	board.SizeOffset = Vector2.new(if body.IsLocal then -SHOW.OwnAside else 0, 0)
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
	local pieces = draw(badge, group)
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
