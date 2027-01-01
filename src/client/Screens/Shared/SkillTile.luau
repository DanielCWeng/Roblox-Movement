--!strict
--[[
	SkillTile: a skill as a tile: its sign on the character's own dark colour, key, name. While it is not ready a dark blind
	hangs over it and rises; when it is gone the tile shines once and clicks. Used by the HUD and by the touch buttons.
]]

local Beacon = require("./Beacon")
local Box = require("../Kit/Box")
local KeyCap = require("../Kit/KeyCap")
local Lay = require("../Kit/Lay")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Sounds = require("../../Sound/Sounds")
local Theme = require("../Kit/Theme")
local Timeline = require("../../Fx/Timeline")
local Vitals = require("../../Vitals")
local Words = require("../Words")

export type SkillTile = {
	Whole: Frame,
	show: (SkillTile, character: any, slot: Vitals.Slot?, withLabels: boolean) -> (),
	cue: (SkillTile, on: boolean) -> (), -- every frame. Press it now: Shared/ComboCoach
	dim: (SkillTile, on: boolean) -> (), -- it isn't its turn: in a lesson only one button asks for anything
	mark: (SkillTile, on: boolean) -> (), -- not the skill that usually lies here
	slideFrom: (SkillTile, way: Vector2, delay: number) -> (), -- its sign comes from another button, that many pixels away
}

local NAME_HEIGHT = 18
local SHINE_SECONDS = 0.28
local SLIDE_SECONDS, HOP = 0.4, 26 -- a sign that changes buttons, and how high it goes over the others
local CUE_SIZE = 1.2 -- how much larger it is while it is asked for
local DIMMED = 0.3 -- how much one still sees of it
local QUIET_UNDER = 0.4 -- a cooldown shorter than this comes and goes without a shine

local SkillTile = {}
SkillTile.__index = SkillTile

-- size: of the square. options.Named: with its name below. options.Button: whose key to show.
-- options.NameHeight: of the line with the name; room for two lines from 28 on. options.Lift: how much higher the labels hang, over whatever is above the tile.
function SkillTile.new(
	props: { [string]: any },
	size: number,
	options: { Named: boolean?, Button: string, Keyed: boolean?, Lift: number?, NameHeight: number? }
): SkillTile
	local named = if options.Named then options.NameHeight or NAME_HEIGHT else 0
	local height = size + named
	props.Size = UDim2.fromOffset(size, height)
	local face, whole = Box(props, { Face = "Maple" })
	local inlay = Make("Frame", {
		Name = "Inlay",
		Position = 3,
		Size = UDim2.new(1, -6, 1, -6 - math.max(0, named - 2)),
		BackgroundColor3 = "Ink",
		ClipsDescendants = true,
		Parent = face,
	})
	local blind = Make("Frame", {
		Name = "Blind",
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = 0.28,
		ZIndex = 3,
		Parent = inlay,
	}, {
		Make("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundColor3 = "Ivory",
			BackgroundTransparency = 0.4,
		}),
	})
	local seconds = Make("TextLabel", {
		Name = "Seconds",
		Font = "Clock",
		TextSize = math.floor(size * 0.34),
		TextColor3 = "Ivory",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
		Parent = inlay,
	}, { Make("UIStroke", { Color = "Ebony", Thickness = Look.TitleOutline }) })
	local shine = Make("Frame", {
		Name = "Shine",
		Size = UDim2.fromScale(0.5, 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(-1, 0.5),
		Rotation = 24,
		BackgroundColor3 = "Ivory",
		BackgroundTransparency = 0.35,
		ZIndex = 5,
		Parent = inlay,
	})
	local lit = Make("Frame", {
		Name = "Lit",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 6,
		Parent = inlay,
	}, {
		Make("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = "Brass" }),
		Make("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = "Brass" }),
		Make("Frame", { Position = UDim2.new(1, -4, 0, 0), Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = "Brass" }),
		Make("Frame", { Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = "Brass" }),
	})
	local name = if options.Named
		then Make("TextLabel", {
			Name = "MoveName",
			Text = "",
			TextSize = Look.Tiny,
			TextScaled = true,
			Position = UDim2.new(0, 2, 1, -named + 1),
			Size = UDim2.new(1, -4, 0, named - 3),
			Parent = face,
		}, { Make("UITextSizeConstraint", { MinTextSize = 9, MaxTextSize = Look.Tiny + 1 }) })
		else nil
	local key = if options.Keyed ~= false
		then KeyCap.of(options.Button, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(4, 2),
			ZIndex = 8,
			Parent = face,
		})
		else nil
	local veil = Make("Frame", {
		Name = "Veil",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = DIMMED,
		Visible = false,
		ZIndex = 10,
		Parent = whole,
	})
	local labels = Make("Frame", {
		Name = "Labels",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -6 - (options.Lift or 0)),
		Size = UDim2.fromOffset(150, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 9,
		Parent = face,
	}, { Lay.column(2, "Center", "Bottom") })
	return setmetatable({
		Whole = whole,
		Face = face,
		Inlay = inlay,
		Blind = blind,
		Seconds = seconds,
		Shine = shine,
		LitFrame = lit,
		Key = key,
		Veil = veil,
		Beacon = nil,
		Cued = false,
		Marked = false,
		Scale = Make("UIScale", { Parent = whole }),
		NameLabel = name,
		LabelsFrame = labels,
		SignSize = math.floor((size - 14) * 0.86 / 12) * 12,
		Move = nil,
		Character = nil,
		LastReadyIn = 0,
		LockedBy = nil,
	}, SkillTile) :: any
end

local function redraw(self: any, character: any, slot: Vitals.Slot)
	self.Move, self.Character = slot.Move, character.Id
	local colors = Theme.character(character)
	self.Inlay.BackgroundColor3 = colors.Ink
	if self.Sign then
		self.Sign:Destroy()
	end
	self.Sign = Sign(Signs.move(character, slot.Move), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = self.SignSize,
		Parent = self.Inlay,
	}, { Paper = "Ivory", Main = colors.Main, Accent = colors.Accent })
	if self.NameLabel then
		self.NameLabel.Text = slot.Name
	end
	for _, old in self.LabelsFrame:GetChildren() do
		if old:IsA("TextLabel") then
			old:Destroy()
		end
	end
	for i, label in slot.Labels do
		Make("TextLabel", {
			Text = KeyCap.spell(label),
			TextSize = Look.Tiny - 1,
			TextColor3 = "Ivory",
			BackgroundColor3 = "Ebony",
			LayoutOrder = i,
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = self.LabelsFrame,
		}, { Lay.pad(5, 0) })
	end
end

local function shineOnce(self: any)
	if Motion.isReduced() then
		return
	end
	Timeline.add(SHINE_SECONDS, function(t)
		self.Shine.Position = UDim2.fromScale(-0.6 + 2.2 * t, 0.5)
	end, function()
		self.Shine.Position = UDim2.fromScale(-1, 0.5)
	end)
end

local function paint(self: any)
	self.Face.BackgroundColor3 = Theme.color(if self.Cued then "Flag" elseif self.Marked then "Sky" else "Maple")
end

-- The wood turns red, it grows, and a frame and an arrow say "this one".
function SkillTile.cue(self: any, on: boolean)
	if self.Cued ~= on then
		self.Cued = on
		paint(self)
		self.Whole.ZIndex = if on then 5 else 1
		self.Scale.Scale = if on then CUE_SIZE else 1
		if self.NameLabel then
			self.NameLabel.TextColor3 = Theme.color(if on then "Ivory" else "Ebony")
		end
		if self.Beacon then
			self.Beacon:remove()
		end
		self.Beacon = if on then Beacon.new(self.Whole) else nil
	elseif self.Beacon then
		self.Beacon:step()
	end
end

function SkillTile.dim(self: any, on: boolean)
	if self.Veil.Visible ~= on then
		self.Veil.Visible = on
		if self.Key then
			self.Key.Visible = not on
		end
	end
end

function SkillTile.mark(self: any, on: boolean)
	self.Marked = on
	paint(self)
end

function SkillTile.slideFrom(self: any, way: Vector2, delay: number)
	if Motion.isReduced() then
		return
	end
	local inlay: Frame = self.Inlay
	local home = UDim2.fromOffset(3, 3)
	-- Those that go to the right pass above, those that go to the left below: one can follow each of them.
	local hop = if way.X < 0 then -HOP else HOP
	local function at(t: number)
		local left = 1 - t * t * (3 - 2 * t)
		inlay.Position = home + UDim2.fromOffset(way.X * left, way.Y * left + hop * math.sin(t * math.pi))
	end
	at(0)
	Timeline.add(SLIDE_SECONDS, at, function()
		inlay.Position = home
	end, delay)
end

function SkillTile.show(self: any, character: any, slot: Vitals.Slot?, withLabels: boolean)
	self.Whole.Visible = slot ~= nil
	if not slot then
		return
	end
	if self.Move ~= slot.Move or self.Character ~= character.Id then
		redraw(self, character, slot)
	end
	local left = slot.ReadyIn
	if left > 0 then
		self.Blind.Size = UDim2.fromScale(1, math.clamp(left / math.max(slot.Cooldown, 0.1), 0.02, 1))
		self.Seconds.Text = if left >= 10 then tostring(math.ceil(left)) else string.format("%.1f", left)
		self.Longest = math.max(self.Longest or 0, left)
	elseif self.LastReadyIn > 0 then
		self.Blind.Size = UDim2.fromScale(1, 0)
		self.Seconds.Text = ""
		if (self.Longest or 0) > QUIET_UNDER then
			shineOnce(self)
			Sounds.play("Ready")
		end
		self.Longest = 0
	end
	self.LastReadyIn = left
	local lit = slot.Lit and not self.Cued
	if self.LitFrame.Visible ~= lit then
		self.LitFrame.Visible = lit
	end
	if self.LockedBy ~= slot.Locked then
		self.LockedBy = slot.Locked
		self.Sign.Visible = slot.Locked == nil
		if self.Bar then
			self.Bar:Destroy()
			self.Bar = nil
		end
		if slot.Locked then
			self.Bar = Sign(if slot.Locked == "Traded" then Signs.status("Traded") else Signs.button("Lock"), {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = self.SignSize,
				ZIndex = 2,
				Parent = self.Inlay,
			}, { Paper = "Quiet", Main = "Walnut" })
		end
		if self.NameLabel then
			self.NameLabel.Text = if slot.Locked then (Words.Refused[slot.Locked] or slot.Name) else slot.Name
		end
	end
	local labels = withLabels and #slot.Labels > 0
	if self.LabelsFrame.Visible ~= labels then
		self.LabelsFrame.Visible = labels
	end
end

return SkillTile
