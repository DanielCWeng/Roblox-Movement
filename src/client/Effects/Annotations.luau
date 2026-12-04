--[[
	Annotations: chess-annotation badges above a character, in the style of Chess.com's Game Review icons
	(a filled circle with a white symbol). Ten kinds, all in Config.Annotations:
	  Brilliant !!  Great !  Best (star)  Excellent (thumbs-up)  Good (tick)  Book (book)
	  Inaccuracy ?!  Mistake ?  Miss (cross)  Blunder ??

	Every badge:
	  - sits up and to the right of the head ON SCREEN (camera-space StudsOffset), whatever the camera angle;
	  - has a white ring and a dark outer ring so it reads against bright effects;
	  - keeps its symbol inside the circle with padding (UIPadding);
	  - pops in, rises and fades, but never renders smaller than Config.Annotations.MinPixels;
	  - stacks above a badge that fired on the same character moments earlier instead of overlapping it.
	Icons are drawn from plain Frames (strips from src/shared/Util/Badges.luau): no emoji, no image assets.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Vec = require(Shared.Util.Vec)
local Badges = require(Shared.Util.Badges)

local Annotations = {}

type Fade = { obj: GuiObject, prop: string, base: number }
type Live = {
	bb: BillboardGui,
	head: BasePart,
	model: Instance,
	scale: UIScale,
	fades: { Fade },
	firedAt: number,
	hold: number,
	slot: number,
}

local live: { Live } = {}
local loop: RBXScriptConnection? = nil

local function circle(parent: Instance, size: UDim2, color: Color3, z: number): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = size
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.ZIndex = z
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = f
	f.Parent = parent
	return f
end

local function easeOutBack(t: number): number
	local c1 = 1.70158
	local c3 = c1 + 1
	local u = t - 1
	return 1 + c3 * u * u * u + c1 * u * u
end

-- On-screen pixels per stud at `pos` for the current camera.
local function pixelsPerStud(pos: Vector3): number
	local cam = workspace.CurrentCamera
	if not cam then
		return 20
	end
	local depth = math.max(-cam.CFrame:PointToObjectSpace(pos).Z, 0.5)
	local halfFov = math.rad(cam.FieldOfView) / 2
	return cam.ViewportSize.Y / (2 * math.tan(halfFov) * depth)
end

local function step()
	local A = Config.Annotations
	local now = os.clock()
	local offset = Vec.v3(A.OffsetStuds)
	for i = #live, 1, -1 do
		local b = live[i]
		local t = now - b.firedAt
		if t >= b.hold or not b.bb.Parent or not b.head.Parent then
			b.bb:Destroy()
			table.remove(live, i)
			continue
		end
		-- Size: the badge's size in studs, but never fewer than MinPixels on screen.
		local px = math.max(A.MinPixels, A.SizeStuds * pixelsPerStud(b.head.Position))
		b.bb.Size = UDim2.fromOffset(px, px)
		-- Pop in, then rise.
		b.scale.Scale = 0.2 + 0.8 * easeOutBack(math.clamp(t / A.PopInSeconds, 0, 1))
		local rise = A.RiseStuds * (1 - (1 - t / b.hold) ^ 2)
		b.bb.StudsOffset = offset + Vector3.new(0, rise, 0)
		-- Fade over the last part of its life.
		local fadeStart = b.hold * (1 - A.FadeFraction)
		local alpha = if t < fadeStart then 1 else 1 - (t - fadeStart) / (b.hold - fadeStart)
		for _, f in b.fades do
			(f.obj :: any)[f.prop] = 1 - (1 - f.base) * alpha
		end
	end
	if #live == 0 and loop then
		loop:Disconnect()
		loop = nil
	end
end

local function buildSymbol(area: Frame, spec: any, fill: Color3, symbolColor: Color3, fades: { Fade })
	local A = Config.Annotations
	if spec.Icon then
		local inset = A.IconInset
		local icon = Instance.new("Frame")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromScale(1 - 2 * inset, 1 - 2 * inset)
		icon.ZIndex = 4
		icon.Parent = area
		for _, s in Badges.spans(spec.Icon, A.IconRows) do
			local strip = Instance.new("Frame")
			strip.BorderSizePixel = 0
			strip.Position = UDim2.fromScale(s.X0, s.Y0)
			-- +1 px so neighbouring strips never show a hairline gap after pixel rounding.
			strip.Size = UDim2.new(s.X1 - s.X0, 0, s.Y1 - s.Y0, 1)
			strip.BackgroundColor3 = if s.Kind == "Cut" then fill else symbolColor
			strip.ZIndex = if s.Kind == "Cut" then 6 else 5
			strip.Parent = icon
			table.insert(fades, { obj = strip, prop = "BackgroundTransparency", base = 0 })
		end
	else
		local label = Instance.new("TextLabel")
		label.Name = "Symbol"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = spec.Text or "?"
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = symbolColor
		label.ZIndex = 5
		label.Parent = area
		table.insert(fades, { obj = label, prop = "TextTransparency", base = 0 })
	end
end

function Annotations.show(model: Instance?, kind: string, holdSeconds: number?)
	local A = Config.Annotations
	local spec = A[kind]
	if not spec or type(spec) ~= "table" or not spec.Color or not model then
		return
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	if not head or not head:IsA("BasePart") then
		return
	end
	local now = os.clock()

	-- Stack above any badge that fired on this character moments ago.
	local mine = {}
	for _, b in live do
		if b.model == model then
			table.insert(mine, { firedAt = b.firedAt, slot = b.slot })
		end
	end
	local slot = Badges.pickSlot(mine, now, A.StackWindowSeconds)

	local fill = Vec.color(spec.Color)
	local symbolColor = Vec.color(spec.SymbolColor or A.SymbolColor)
	local fades: { Fade } = {}

	local bb = Instance.new("BillboardGui")
	bb.Name = "Annotation_" .. kind
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.StudsOffset = Vec.v3(A.OffsetStuds) -- camera space: always up-right of the head on screen
	bb.SizeOffset = Vector2.new(A.AnchorSizeOffset[1], A.AnchorSizeOffset[2] + slot * A.StackStep)
	local px = math.max(A.MinPixels, A.SizeStuds * pixelsPerStud(head.Position))
	bb.Size = UDim2.fromOffset(px, px)

	local content = Instance.new("Frame")
	content.Name = "Badge"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	content.Parent = bb
	local scale = Instance.new("UIScale")
	scale.Scale = 0.2
	scale.Parent = content

	local outerPx = A.OuterRingPixels
	local innerPx = A.InnerRingPixels
	local outer = circle(content, UDim2.fromScale(1, 1), Vec.color(A.OuterRingColor), 1)
	local ring = circle(outer, UDim2.new(1, -2 * outerPx, 1, -2 * outerPx), Vec.color(A.InnerRingColor), 2)
	local disc = circle(ring, UDim2.new(1, -2 * innerPx, 1, -2 * innerPx), fill, 3)
	for _, f in { outer, ring, disc } do
		table.insert(fades, { obj = f, prop = "BackgroundTransparency", base = 0 })
	end

	-- The symbol lives inside padding so it never touches the circle's edge.
	local area = Instance.new("Frame")
	area.Name = "SymbolArea"
	area.BackgroundTransparency = 1
	area.Size = UDim2.fromScale(1, 1)
	area.ZIndex = 4
	area.Parent = disc
	local pad = Instance.new("UIPadding")
	local p = UDim.new(A.SymbolPadding, 0)
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = p, p, p, p
	pad.Parent = area
	local inner = Instance.new("Frame")
	inner.BackgroundTransparency = 1
	inner.Size = UDim2.fromScale(1, 1)
	inner.ZIndex = 4
	inner.Parent = area
	buildSymbol(inner, spec, fill, symbolColor, fades)

	bb.Parent = head
	table.insert(live, {
		bb = bb,
		head = head,
		model = model,
		scale = scale,
		fades = fades,
		firedAt = now,
		hold = holdSeconds or A.PopSeconds,
		slot = slot,
	})
	if not loop then
		loop = RunService.RenderStepped:Connect(step)
	end
end

return Annotations
